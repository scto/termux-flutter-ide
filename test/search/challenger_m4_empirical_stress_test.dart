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

class _MockSSHService extends Mock implements SSHService {}

void main() {
  group('1. escapeShellArg Extreme Edge-Case Strings Tests', () {
    test('1.1 Extreme injection payload with single/double quotes, dollar, backticks, semicolons', () {
      final payload = r"foo'bar" + '"' + r"baz$qux`test; rm -rf /; echo 'hi'";
      final escaped = escapeShellArg(payload);

      // Single quotes inside payload replaced with '\''
      expect(escaped.startsWith("'"), isTrue);
      expect(escaped.endsWith("'"), isTrue);
      expect(escaped.contains(r"'\''"), isTrue);
      // Double quotes, dollar signs, backticks are safely wrapped within POSIX single quotes
      expect(escaped, equals(r"'foo'\''bar" + '"' + r"baz$qux`test; rm -rf /; echo '\''hi'\'''"));
    });

    test('1.2 Multi-line strings with newlines, carriage returns, tabs', () {
      const multiline = "line1\nline2\r\nline3\ttabbed";
      final escaped = escapeShellArg(multiline);
      expect(escaped, equals("'line1\nline2\r\nline3\ttabbed'"));
    });

    test('1.3 Shell operators, subshells, and environment variables', () {
      const payload = r'$(whoami); ${PATH} && rm -rf ~ || exit 1 | cat > /tmp/out';
      final escaped = escapeShellArg(payload);
      expect(escaped, equals(r"'$(whoami); ${PATH} && rm -rf ~ || exit 1 | cat > /tmp/out'"));
    });

    test('1.4 Consecutive single quotes and complex quote combinations', () {
      const payload = "''''a'b''c'";
      final escaped = escapeShellArg(payload);
      expect(escaped, equals(r"''\'''\'''\'''\''a'\''b'\'''\''c'\'''"));
    });

    test('1.5 Windows paths and backslashes', () {
      const payload = r'C:\Program Files\App\config.json';
      final escaped = escapeShellArg(payload);
      expect(escaped, equals(r"'C:\Program Files\App\config.json'"));
    });

    test('1.6 Empty string and whitespace strings', () {
      expect(escapeShellArg(''), equals("''"));
      expect(escapeShellArg('   '), equals("'   '"));
      expect(escapeShellArg('\t\n'), equals("'\t\n'"));
    });

    test('1.7 Unicode and Emojis', () {
      const payload = r"你好'世界'🎉$PATH;";
      final escaped = escapeShellArg(payload);
      expect(escaped, equals(r"'你好'\''世界'\''🎉$PATH;'"));
    });
  });

  group('2. Search Provider Grep Command Generation & Execution Tests', () {
    late _MockSSHService mockSSH;
    late SearchService searchService;

    setUp(() {
      mockSSH = _MockSSHService();
      searchService = SearchService(mockSSH);
    });

    test('2.1 Fixed string search generates grep with -F flag and escaped query/dir', () async {
      when(() => mockSSH.isConnected).thenReturn(true);
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '/app/lib/main.dart:5:print("hello");\n');

      const options = SearchOptions(
        isRegex: false,
        isCaseSensitive: false,
        isWholeWord: false,
      );

      final results = await searchService.search("hello'world", '/app/dir', options);

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured.contains('grep -r -n -I -i -F'), isTrue);
      expect(captured.contains("--exclude-dir={.git,.dart_tool,.fvm,build,node_modules,.idea}"), isTrue);
      expect(captured.contains("'hello'\\''world'"), isTrue);
      expect(captured.contains("'/app/dir'"), isTrue);
      expect(results.length, 1);
    });

    test('2.2 Regex search generates grep with -E flag', () async {
      when(() => mockSSH.isConnected).thenReturn(true);
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '/app/lib/main.dart:10:int val = 42;\n');

      const options = SearchOptions(
        isRegex: true,
        isCaseSensitive: true,
        isWholeWord: true,
      );

      await searchService.search(r'\b\d+\b', '/app/dir', options);

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured.contains('grep -r -n -I -E -w'), isTrue);
      expect(captured.contains("-i"), isFalse);
      expect(captured.contains(r"'\b\d+\b'"), isTrue);
    });

    test('2.3 Comma-separated include and exclude patterns generate multiple escaped arguments', () async {
      when(() => mockSSH.isConnected).thenReturn(true);
      when(() => mockSSH.execute(any())).thenAnswer((_) async => '');

      const options = SearchOptions(
        includePattern: '*.dart, *.kt, *.xml',
        excludePattern: '*.g.dart, *.freezed.dart',
      );

      await searchService.search('test', '/app', options);

      final captured = verify(() => mockSSH.execute(captureAny())).captured.last as String;
      expect(captured.contains("--include='*.dart' --include='*.kt' --include='*.xml'"), isTrue);
      expect(captured.contains("--exclude='*.g.dart' --exclude='*.freezed.dart'"), isTrue);
    });

    test('2.4 Remote search parses outputs with extra colons in line content correctly', () async {
      when(() => mockSSH.isConnected).thenReturn(true);
      when(() => mockSSH.execute(any())).thenAnswer(
        (_) async => '/path/to/file.dart:123:final url = "http://localhost:8080/api:v1";\n',
      );

      final results = await searchService.search('http', '/path');
      expect(results.length, equals(1));
      expect(results.first.filePath, equals('/path/to/file.dart'));
      expect(results.first.lineNumber, equals(123));
      expect(results.first.lineContent, equals('final url = "http://localhost:8080/api:v1";'));
      expect(results.first.column, equals(14));
    });

    test('2.5 Empty or whitespace query returns empty list immediately', () async {
      final results1 = await searchService.search('', '/path');
      final results2 = await searchService.search('   \t\n  ', '/path');

      expect(results1, isEmpty);
      expect(results2, isEmpty);
      verifyNever(() => mockSSH.execute(any()));
    });
  });

  group('3. In-File Replace Operations Empirical Tests', () {
    late CodeController controller;

    setUp(() {
      controller = CodeController(
        text: 'const a = 100;\nconst b = 200;\nconst c = 300;\nprint("value: 100");',
      );
    });

    Widget buildFindReplaceWidget({required CodeController ctrl, bool showReplace = true}) {
      return ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: FindReplaceBar(
              controller: ctrl,
              initialShowReplace: showReplace,
              onClose: () {},
            ),
          ),
        ),
      );
    }

    testWidgets('3.1 Replace single replaces current match and updates search matches', (tester) async {
      await tester.pumpWidget(buildFindReplaceWidget(ctrl: controller));
      await tester.pumpAndSettle();

      // Enter '100' in find field
      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pumpAndSettle();

      expect(find.text('1/2'), findsOneWidget);

      // Enter '999' in replace field
      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, '999');
      await tester.pumpAndSettle();

      // Tap single replace button
      await tester.tap(find.text('Replace'));
      await tester.pumpAndSettle();

      // First '100' should be replaced with '999'
      expect(controller.text.startsWith('const a = 999;'), isTrue);
      // Remaining matches count updated to 1/1
      expect(find.text('1/1'), findsOneWidget);
    });

    testWidgets('3.2 Replace All replaces all occurrences of target string', (tester) async {
      await tester.pumpWidget(buildFindReplaceWidget(ctrl: controller));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'const');
      await tester.pumpAndSettle();

      expect(find.text('1/3'), findsOneWidget);

      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, 'final');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace all'));
      await tester.pumpAndSettle();

      expect(controller.text.contains('final a = 100;'), isTrue);
      expect(controller.text.contains('final b = 200;'), isTrue);
      expect(controller.text.contains('final c = 300;'), isTrue);
      expect(controller.text.contains('const'), isFalse);
    });

    testWidgets('3.3 Replace with empty string (deletion)', (tester) async {
      await tester.pumpWidget(buildFindReplaceWidget(ctrl: controller));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'const ');
      await tester.pumpAndSettle();

      expect(find.text('1/3'), findsOneWidget);

      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, '');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace all'));
      await tester.pumpAndSettle();

      expect(controller.text.contains('a = 100;\nb = 200;\nc = 300;'), isTrue);
    });

    testWidgets('3.4 Regex replace replaces regex matches', (tester) async {
      await tester.pumpWidget(buildFindReplaceWidget(ctrl: controller));
      await tester.pumpAndSettle();

      // Enable Regex
      await tester.tap(find.text('.*'));
      await tester.pumpAndSettle();

      // Find digits regex \d+
      await tester.enterText(find.byType(TextField).first, r'\d+');
      await tester.pumpAndSettle();

      expect(find.text('1/4'), findsOneWidget);

      // Replace with 'NUM'
      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, 'NUM');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace all'));
      await tester.pumpAndSettle();

      expect(controller.text.contains('const a = NUM;'), isTrue);
      expect(controller.text.contains('const b = NUM;'), isTrue);
      expect(controller.text.contains('const c = NUM;'), isTrue);
      expect(controller.text.contains('print("value: NUM");'), isTrue);
    });

    testWidgets('3.5 Replace with empty find query does not alter document', (tester) async {
      await tester.pumpWidget(buildFindReplaceWidget(ctrl: controller));
      await tester.pumpAndSettle();

      final initialText = controller.text;

      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, 'SOMETHING');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace all'));
      await tester.pumpAndSettle();

      expect(controller.text, equals(initialText));
    });

    testWidgets('3.6 Replace handles invalid regex query without throwing', (tester) async {
      await tester.pumpWidget(buildFindReplaceWidget(ctrl: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('.*'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, r'[\invalid');
      await tester.pumpAndSettle();

      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, 'REPLACEMENT');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace all'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('4. Line/Column Jump Boundary Conditions Tests', () {
    int calculateJumpOffset(String text, int lineNumber, [int? column]) {
      final lineIndex = lineNumber - 1;
      final lines = text.split('\n');
      if (lineIndex < 0 || lineIndex >= lines.length) return -1; // Out of bounds indicator

      int lineStartOffset = 0;
      for (int i = 0; i < lineIndex; i++) {
        lineStartOffset += lines[i].length + 1;
      }

      final currentLineLength = lines[lineIndex].length;
      int targetOffset = lineStartOffset;

      if (column != null && column > 0) {
        final colOffset = column - 1;
        if (colOffset > currentLineLength) {
          targetOffset = lineStartOffset + currentLineLength;
        } else {
          targetOffset = lineStartOffset + colOffset;
        }
      }
      return targetOffset;
    }

    const testDoc = 'first line (10 chars)\nsecond line (11 chars)\nthird';

    test('4.1 Line 0 (invalid 1-indexed line) returns out of bounds (-1)', () {
      final offset = calculateJumpOffset(testDoc, 0, 1);
      expect(offset, equals(-1));
    });

    test('4.2 Negative line numbers return out of bounds (-1)', () {
      expect(calculateJumpOffset(testDoc, -1, 1), equals(-1));
      expect(calculateJumpOffset(testDoc, -100, 5), equals(-1));
    });

    test('4.3 Line number exceeding document total lines returns out of bounds (-1)', () {
      // testDoc has 3 lines (lines 1..3). Line 4 or 100 is out of bounds.
      expect(calculateJumpOffset(testDoc, 4, 1), equals(-1));
      expect(calculateJumpOffset(testDoc, 100, 1), equals(-1));
    });

    test('4.4 Line 1 Column 1 returns start of document offset 0', () {
      expect(calculateJumpOffset(testDoc, 1, 1), equals(0));
    });

    test('4.5 Column null or <= 0 defaults to start of line', () {
      // Line 2 starts after "first line (10 chars)\n" (22 chars) -> offset 22
      expect(calculateJumpOffset(testDoc, 2, null), equals(22));
      expect(calculateJumpOffset(testDoc, 2, 0), equals(22));
      expect(calculateJumpOffset(testDoc, 2, -5), equals(22));
    });

    test('4.6 Column within line bounds calculates precise offset', () {
      // Line 2 ("second line (11 chars)"). Start offset = 22. Column 8 -> offset = 22 + 7 = 29
      final offset = calculateJumpOffset(testDoc, 2, 8);
      expect(offset, equals(29));
      expect(testDoc.substring(offset, offset + 4), equals('line'));
    });

    test('4.7 Column exceeding line length clamps to end of line', () {
      // Line 2 length = 22. Line 2 end offset = 22 + 22 = 44.
      final offset = calculateJumpOffset(testDoc, 2, 999);
      expect(offset, equals(44));
    });

    test('4.8 Empty document handling', () {
      expect(calculateJumpOffset('', 1, 1), equals(0));
      expect(calculateJumpOffset('', 1, 10), equals(0));
      expect(calculateJumpOffset('', 2, 1), equals(-1));
    });
  });
}
