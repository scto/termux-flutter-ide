import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/search/search_providers.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';

import 'package:mocktail/mocktail.dart';

class _FakeSSHService extends Mock implements SSHService {}

void main() {
  group('SearchResult Model Tests', () {
    test('SearchResult constructor sets all fields correctly including column & matchLength', () {
      final result = SearchResult(
        filePath: '/home/user/project/lib/main.dart',
        lineNumber: 42,
        lineContent: 'void main() {',
        matchText: 'main',
        column: 6,
        matchLength: 4,
      );

      expect(result.filePath, '/home/user/project/lib/main.dart');
      expect(result.lineNumber, 42);
      expect(result.lineContent, 'void main() {');
      expect(result.matchText, 'main');
      expect(result.column, 6);
      expect(result.matchLength, 4);
    });

    test('SearchResult defaults column to 1 and matchLength to matchText.length', () {
      final result = SearchResult(
        filePath: '/test.dart',
        lineNumber: 1,
        lineContent: 'hello',
        matchText: 'hello',
      );
      expect(result.column, 1);
      expect(result.matchLength, 5);
    });
  });

  group('SearchOptions & Notifier Tests', () {
    test('SearchOptions copyWith and equality work', () {
      const options1 = SearchOptions(
        isCaseSensitive: true,
        isRegex: false,
        isWholeWord: true,
        includePattern: '*.dart',
        excludePattern: '*.g.dart',
      );

      final options2 = options1.copyWith(isRegex: true);

      expect(options1 == options2, false);
      expect(options2.isRegex, true);
      expect(options2.isCaseSensitive, true);
      expect(options2.isWholeWord, true);
      expect(options2.includePattern, '*.dart');
      expect(options2.excludePattern, '*.g.dart');
    });

    test('SearchOptionsNotifier toggles options correctly', () {
      final container = ProviderContainer();

      expect(container.read(searchOptionsProvider).isCaseSensitive, false);
      container.read(searchOptionsProvider.notifier).toggleCaseSensitive();
      expect(container.read(searchOptionsProvider).isCaseSensitive, true);

      expect(container.read(searchOptionsProvider).isWholeWord, false);
      container.read(searchOptionsProvider.notifier).toggleWholeWord();
      expect(container.read(searchOptionsProvider).isWholeWord, true);

      expect(container.read(searchOptionsProvider).isRegex, false);
      container.read(searchOptionsProvider.notifier).toggleRegex();
      expect(container.read(searchOptionsProvider).isRegex, true);

      container.read(searchOptionsProvider.notifier).setIncludePattern('*.dart');
      expect(container.read(searchOptionsProvider).includePattern, '*.dart');

      container.read(searchOptionsProvider.notifier).setExcludePattern('*.g.dart');
      expect(container.read(searchOptionsProvider).excludePattern, '*.g.dart');

      container.read(searchOptionsProvider.notifier).reset();
      expect(container.read(searchOptionsProvider), const SearchOptions());
    });
  });

  group('SearchQueryNotifier Tests', () {
    test('initial state is empty string', () {
      final container = ProviderContainer();
      final query = container.read(searchQueryProvider);
      expect(query, '');
    });

    test('setQuery updates the state', () {
      final container = ProviderContainer();

      container.read(searchQueryProvider.notifier).setQuery('flutter');
      expect(container.read(searchQueryProvider), 'flutter');

      container.read(searchQueryProvider.notifier).setQuery('dart');
      expect(container.read(searchQueryProvider), 'dart');
    });

    test('setQuery with empty string clears the query', () {
      final container = ProviderContainer();

      container.read(searchQueryProvider.notifier).setQuery('test');
      expect(container.read(searchQueryProvider), 'test');

      container.read(searchQueryProvider.notifier).setQuery('');
      expect(container.read(searchQueryProvider), '');
    });
  });

  group('SearchService Local Offline & Remote Tests', () {
    late Directory tempDir;
    late _FakeSSHService fakeSSH;
    late SearchService searchService;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('search_test_');
      fakeSSH = _FakeSSHService();
      searchService = SearchService(fakeSSH);
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('Local offline search finds text in files with column coordinates', () async {
      when(() => fakeSSH.isConnected).thenReturn(false);

      final file = File('${tempDir.path}/sample.dart');
      file.writeAsStringSync('void main() {\n  print("Hello Flutter");\n}');

      final results = await searchService.search('Hello', tempDir.path);
      expect(results.length, 1);
      expect(results[0].lineNumber, 2);
      expect(results[0].column, 10);
      expect(results[0].matchText, 'Hello');
    });

    test('Local offline search supports regex and whole word options', () async {
      when(() => fakeSSH.isConnected).thenReturn(false);

      final file = File('${tempDir.path}/app.dart');
      file.writeAsStringSync('int count = 10;\nint counter = 20;');

      const options = SearchOptions(isWholeWord: true);
      final results = await searchService.search('count', tempDir.path, options);
      expect(results.length, 1);
      expect(results[0].lineNumber, 1);
      expect(results[0].matchText, 'count');
    });

    test('Local offline search respects include and exclude patterns', () async {
      when(() => fakeSSH.isConnected).thenReturn(false);

      final file1 = File('${tempDir.path}/a.dart');
      file1.writeAsStringSync('target string');
      final file2 = File('${tempDir.path}/b.g.dart');
      file2.writeAsStringSync('target string');

      const options = SearchOptions(excludePattern: '*.g.dart');
      final results = await searchService.search('target', tempDir.path, options);
      expect(results.length, 1);
      expect(results[0].filePath.endsWith('a.dart'), true);
    });

    test('Remote SSH search constructs grep command with safe single-quote escaping and flags', () async {
      when(() => fakeSSH.isConnected).thenReturn(true);
      when(() => fakeSSH.execute(any())).thenAnswer(
          (_) async => "/remote/lib/main.dart:10:void main's() {");

      const options = SearchOptions(
        isCaseSensitive: true,
        isRegex: true,
        isWholeWord: true,
        includePattern: '*.dart',
        excludePattern: '*.g.dart',
      );

      final results = await searchService.search("main's", '/remote/dir', options);

      final captured = verify(() => fakeSSH.execute(captureAny())).captured;
      final executedCommand = captured.last as String;

      expect(executedCommand.contains('-r -n -I'), true);
      expect(executedCommand.contains('-E'), true);
      expect(executedCommand.contains('-w'), true);
      expect(executedCommand.contains("--include='*.dart'"), true);
      expect(executedCommand.contains("--exclude='*.g.dart'"), true);
      expect(executedCommand.contains("'main'\\''s'"), true);
      expect(executedCommand.contains("'/remote/dir'"), true);

      expect(results.length, 1);
      expect(results[0].filePath, '/remote/lib/main.dart');
      expect(results[0].lineNumber, 10);
      expect(results[0].column, 6);
    });

    test('Remote SSH search uses -e flag to prevent option flag injection for queries starting with dash', () async {
      when(() => fakeSSH.isConnected).thenReturn(true);
      when(() => fakeSSH.execute(any())).thenAnswer(
          (_) async => "/remote/lib/main.dart:1:final v = -v;");

      final results = await searchService.search("-v", '/remote/dir');

      final captured = verify(() => fakeSSH.execute(captureAny())).captured;
      final executedCommand = captured.last as String;

      expect(executedCommand.contains("-e '-v'"), true);
      expect(results.length, 1);
    });

    test('findFiles uses escapeShellArg for directory and pattern in SSH find command', () async {
      when(() => fakeSSH.execute(any())).thenAnswer(
          (_) async => "/remote/dir's/main.dart\n/remote/dir's/app.dart");

      final files = await searchService.findFiles("main's", "/remote/dir's");

      final captured = verify(() => fakeSSH.execute(captureAny())).captured;
      final executedCommand = captured.last as String;

      expect(executedCommand.contains("find '/remote/dir'\\''s' -name '*main'\\''s*'"), true);
      expect(files.length, 2);
    });
  });

  group('Shell String Escaping Tests', () {
    test('escapeShellArg handles empty string', () {
      expect(escapeShellArg(''), "''");
    });

    test('escapeShellArg wraps normal strings in single quotes', () {
      expect(escapeShellArg('hello'), "'hello'");
      expect(escapeShellArg('hello world'), "'hello world'");
    });

    test('escapeShellArg safely escapes single quotes', () {
      expect(escapeShellArg("don't"), "'don'\\''t'");
      expect(escapeShellArg("a'b'c"), "'a'\\''b'\\''c'");
    });

    test('escapeShellArg safely escapes shell special characters and quotes', () {
      expect(escapeShellArg(r'"$VAR"'), '\'"\$VAR"\'');
      expect(escapeShellArg('`id`'), '\'`id`\'');
      expect(escapeShellArg('foo; bar && baz | qux'), '\'foo; bar && baz | qux\'');
      expect(escapeShellArg(r'path\to\file'), '\'path\\to\\file\'');
    });
  });
}


