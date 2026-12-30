import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:termux_flutter_ide/search/search_providers.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';
import 'package:termux_flutter_ide/editor/find_replace_bar.dart';
import 'package:termux_flutter_ide/editor/editor_request_provider.dart';

class _MockSSHService extends Mock implements SSHService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Challenger M4-3: Dash-Prefixed Grep Query Protection Tests', () {
    late _MockSSHService mockSSH;
    late SearchService searchService;

    setUp(() {
      mockSSH = _MockSSHService();
      searchService = SearchService(mockSSH);
    });

    test('1.1 Remote search with "-v" query uses "-e \'-v\'"', () async {
      when(() => mockSSH.isConnected).thenReturn(true);
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '/lib/main.dart:1:final v = -v;\n');

      final results = await searchService.search('-v', '/lib');

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured.contains("-e '-v'"), isTrue);
      expect(results.length, equals(1));
    });

    test('1.2 Remote search with "--help" and "--version" query uses "-e"', () async {
      when(() => mockSSH.isConnected).thenReturn(true);
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '/lib/main.dart:2:// use --help for usage\n');

      final results = await searchService.search('--help', '/lib');

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured.contains("-e '--help'"), isTrue);
      expect(results.length, equals(1));
    });

    test('1.3 Remote search with hyphen and single quotes e.g. "-v\'test"', () async {
      when(() => mockSSH.isConnected).thenReturn(true);
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '');

      await searchService.search("-v'test", '/lib');

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured.contains("-e '-v'\\''test'"), isTrue);
    });

    test('1.4 Local search with dash-prefixed query "-v" finds exact matches', () async {
      when(() => mockSSH.isConnected).thenReturn(false);
      final tempDir = Directory.systemTemp.createTempSync('local_dash_test_');

      try {
        final f = File('${tempDir.path}/test.dart');
        f.writeAsStringSync('int a = -v;\nint b = 10;');

        final results = await searchService.search('-v', tempDir.path);
        expect(results.length, equals(1));
        expect(results.first.lineNumber, equals(1));
        expect(results.first.matchText, equals('-v'));
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });

  group('Challenger M4-3: findFiles Shell Escaping & Quotes/Spaces/Dashes Tests', () {
    late _MockSSHService mockSSH;
    late SearchService searchService;

    setUp(() {
      mockSSH = _MockSSHService();
      searchService = SearchService(mockSSH);
    });

    test('2.1 findFiles with spaces and single quotes in path and pattern', () async {
      when(() => mockSSH.execute(any())).thenAnswer((_) async => "/my dir/user's_file.dart\n");

      final files = await searchService.findFiles("user's file", "/my dir/user's repo");

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured, equals("find '/my dir/user'\\''s repo' -name '*user'\\''s file*' -type f 2>/dev/null | head -50"));
      expect(files.length, equals(1));
    });

    test('2.2 findFiles with double quotes and spaces', () async {
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '');

      await searchService.findFiles('pattern "with quotes"', '/dir "name"');

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured, equals('find \'/dir "name"\' -name \'*pattern "with quotes"*\' -type f 2>/dev/null | head -50'));
    });

    test('2.3 findFiles with leading dash in pattern e.g. "-v"', () async {
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '/dir/-v_config.json\n');

      final files = await searchService.findFiles('-v', '/dir');

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured, equals("find '/dir' -name '*-v*' -type f 2>/dev/null | head -50"));
      expect(files.length, equals(1));
    });

    test(r'2.4 findFiles with shell injection payload ($VAR, backticks, semicolons)', () async {
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '');

      await searchService.findFiles(r'$PATH; `id`', r'/path/$USER');

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured, equals(r"find '/path/$USER' -name '*$PATH; `id`*' -type f 2>/dev/null | head -50"));
    });
  });

  group('Challenger M4-3: FindReplaceBar & Jump Logic Integration', () {
    late CodeController controller;

    setUp(() {
      controller = CodeController(
        text: 'void main() {\n  var flag = "-v";\n  print("-v: verbose");\n}',
      );
    });

    Widget buildTestWidget() {
      return ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: FindReplaceBar(
              controller: controller,
              initialShowReplace: true,
              onClose: () {},
            ),
          ),
        ),
      );
    }

    testWidgets('Search and replace with dash-prefixed string "-v" -> "LOG_VERBOSE"', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Enter '-v' in find field
      await tester.enterText(find.byType(TextField).first, '-v');
      await tester.pumpAndSettle();

      expect(find.text('1/2'), findsOneWidget);

      // Enter 'LOG_VERBOSE' in replace field
      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, 'LOG_VERBOSE');
      await tester.pumpAndSettle();

      // Replace All
      await tester.tap(find.text('Replace all'));
      await tester.pumpAndSettle();

      expect(controller.text.contains('var flag = "LOG_VERBOSE";'), isTrue);
      expect(controller.text.contains('print("LOG_VERBOSE: verbose");'), isTrue);
      expect(controller.text.contains('-v'), isFalse);
    });
  });
}
