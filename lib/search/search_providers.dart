import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../termux/ssh_service.dart';
import '../core/providers.dart';
import '../file_manager/file_operations.dart';

/// Search result model
class SearchResult {
  final String filePath;
  final int lineNumber;
  final String lineContent;
  final String matchText;
  final int column;
  final int matchLength;

  SearchResult({
    required this.filePath,
    required this.lineNumber,
    required this.lineContent,
    required this.matchText,
    this.column = 1,
    int? matchLength,
  }) : matchLength = matchLength ?? matchText.length;
}

/// Search options model
class SearchOptions {
  final bool isCaseSensitive;
  final bool isRegex;
  final bool isWholeWord;
  final String includePattern;
  final String excludePattern;

  const SearchOptions({
    this.isCaseSensitive = false,
    this.isRegex = false,
    this.isWholeWord = false,
    this.includePattern = '',
    this.excludePattern = '',
  });

  SearchOptions copyWith({
    bool? isCaseSensitive,
    bool? isRegex,
    bool? isWholeWord,
    String? includePattern,
    String? excludePattern,
  }) {
    return SearchOptions(
      isCaseSensitive: isCaseSensitive ?? this.isCaseSensitive,
      isRegex: isRegex ?? this.isRegex,
      isWholeWord: isWholeWord ?? this.isWholeWord,
      includePattern: includePattern ?? this.includePattern,
      excludePattern: excludePattern ?? this.excludePattern,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchOptions &&
        other.isCaseSensitive == isCaseSensitive &&
        other.isRegex == isRegex &&
        other.isWholeWord == isWholeWord &&
        other.includePattern == includePattern &&
        other.excludePattern == excludePattern;
  }

  @override
  int get hashCode => Object.hash(
        isCaseSensitive,
        isRegex,
        isWholeWord,
        includePattern,
        excludePattern,
      );
}

/// Safely escapes a string argument for POSIX shell commands (e.g. over SSH).
/// Wraps the string in single quotes and replaces internal single quotes with '\''
String escapeShellArg(String arg) {
  if (arg.isEmpty) return "''";
  return "'${arg.replaceAll("'", r"'\''")}'";
}

/// Search Service
class SearchService {
  final SSHService _ssh;

  SearchService(this._ssh);

  /// Search for text in files using grep (remote SSH) or local Dart scan fallback
  Future<List<SearchResult>> search(
    String query,
    String directory, [
    SearchOptions? options,
  ]) async {
    if (query.trim().isEmpty) return [];

    final opts = options ?? const SearchOptions();

    if (_ssh.isConnected) {
      return _searchRemote(query, directory, opts);
    } else {
      return _searchLocal(query, directory, opts);
    }
  }

  Future<List<SearchResult>> _searchRemote(
    String query,
    String directory,
    SearchOptions options,
  ) async {
    final flagList = ['-r', '-n', '-I'];
    if (!options.isCaseSensitive) flagList.add('-i');
    if (options.isRegex) {
      flagList.add('-E');
    } else {
      flagList.add('-F');
    }
    if (options.isWholeWord) flagList.add('-w');

    final flags = flagList.join(' ');
    const excludeDirs =
        '--exclude-dir={.git,.dart_tool,.fvm,build,node_modules,.idea}';

    String includeArg = '';
    if (options.includePattern.trim().isNotEmpty) {
      includeArg = options.includePattern
          .trim()
          .split(',')
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .map((p) => '--include=${escapeShellArg(p)}')
          .join(' ');
    }

    String excludeArg = '';
    if (options.excludePattern.trim().isNotEmpty) {
      excludeArg = options.excludePattern
          .trim()
          .split(',')
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .map((p) => '--exclude=${escapeShellArg(p)}')
          .join(' ');
    }

    final escapedQuery = escapeShellArg(query);
    final escapedDir = escapeShellArg(directory);
    final cmdParts = <String>[
      'grep',
      flags,
      excludeDirs,
      if (includeArg.isNotEmpty) includeArg,
      if (excludeArg.isNotEmpty) excludeArg,
      '-e',
      escapedQuery,
      escapedDir,
      '2>/dev/null',
      '|',
      'head -200',
    ];
    final command = cmdParts.join(' ');

    final output = await _ssh.execute(command);
    if (output.trim().isEmpty) {
      return [];
    }

    final results = <SearchResult>[];
    final lines = output.split('\n');

    RegExp? searchRegExp;
    try {
      final pattern = options.isRegex
          ? (options.isWholeWord ? '\\b($query)\\b' : query)
          : (options.isWholeWord
              ? '\\b${RegExp.escape(query)}\\b'
              : RegExp.escape(query));
      searchRegExp = RegExp(pattern, caseSensitive: options.isCaseSensitive);
    } catch (_) {}

    for (final line in lines) {
      if (line.isEmpty) continue;

      final firstColon = line.indexOf(':');
      if (firstColon == -1) continue;

      final secondColon = line.indexOf(':', firstColon + 1);
      if (secondColon == -1) continue;

      final filePath = line.substring(0, firstColon);
      final lineNumStr = line.substring(firstColon + 1, secondColon);
      final lineContent = line.substring(secondColon + 1);

      final lineNumber = int.tryParse(lineNumStr);
      if (lineNumber == null) continue;

      int column = 1;
      int matchLength = query.length;
      String matchText = query;

      if (searchRegExp != null) {
        final match = searchRegExp.firstMatch(lineContent);
        if (match != null) {
          column = match.start + 1;
          matchLength = match.end - match.start;
          matchText = lineContent.substring(match.start, match.end);
        } else {
          final idx = options.isCaseSensitive
              ? lineContent.indexOf(query)
              : lineContent.toLowerCase().indexOf(query.toLowerCase());
          if (idx != -1) {
            column = idx + 1;
          }
        }
      } else {
        final idx = options.isCaseSensitive
            ? lineContent.indexOf(query)
            : lineContent.toLowerCase().indexOf(query.toLowerCase());
        if (idx != -1) {
          column = idx + 1;
        }
      }

      results.add(SearchResult(
        filePath: filePath,
        lineNumber: lineNumber,
        lineContent: lineContent.trimRight(),
        matchText: matchText,
        column: column,
        matchLength: matchLength,
      ));
    }

    return results;
  }

  Future<List<SearchResult>> _searchLocal(
    String query,
    String directory,
    SearchOptions options,
  ) async {
    final results = <SearchResult>[];
    final dir = Directory(directory);
    if (!await dir.exists()) return [];

    RegExp regExp;
    try {
      final pattern = options.isRegex
          ? (options.isWholeWord ? '\\b($query)\\b' : query)
          : (options.isWholeWord
              ? '\\b${RegExp.escape(query)}\\b'
              : RegExp.escape(query));
      regExp = RegExp(pattern, caseSensitive: options.isCaseSensitive);
    } catch (_) {
      return [];
    }

    final includePatterns = options.includePattern.trim().isEmpty
        ? <String>[]
        : options.includePattern
            .split(',')
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty)
            .toList();

    final excludePatterns = options.excludePattern.trim().isEmpty
        ? <String>[]
        : options.excludePattern
            .split(',')
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty)
            .toList();

    try {
      final stream = dir.list(recursive: true, followLinks: false);
      await for (final entity in stream.handleError((_) {})) {
        if (results.length >= 200) break;
        if (entity is! File) continue;

        final path = entity.path.replaceAll('\\', '/');

        if (path.contains('/.git/') ||
            path.contains('/.dart_tool/') ||
            path.contains('/.fvm/') ||
            path.contains('/build/') ||
            path.contains('/node_modules/') ||
            path.contains('/.idea/')) {
          continue;
        }

        if (includePatterns.isNotEmpty &&
            !_matchesPatterns(path, includePatterns)) {
          continue;
        }
        if (excludePatterns.isNotEmpty &&
            _matchesPatterns(path, excludePatterns)) {
          continue;
        }

        try {
          final fileContent = await entity.readAsString();
          final lines = fileContent.split('\n');
          for (int i = 0; i < lines.length; i++) {
            if (results.length >= 200) break;
            final line = lines[i];
            final matches = regExp.allMatches(line);
            for (final m in matches) {
              if (results.length >= 200) break;
              final col = m.start + 1;
              final len = m.end - m.start;
              final matchText = line.substring(m.start, m.end);
              results.add(SearchResult(
                filePath: path,
                lineNumber: i + 1,
                lineContent: line.trimRight(),
                matchText: matchText,
                column: col,
                matchLength: len,
              ));
            }
          }
        } catch (_) {
          // Skip binary or unreadable files
        }
      }
    } catch (_) {}

    return results;
  }

  bool _matchesPatterns(String path, List<String> patterns) {
    final fileName = path.split('/').last;
    for (final p in patterns) {
      final escaped =
          RegExp.escape(p).replaceAll(r'\*', '.*').replaceAll(r'\?', '.');
      final globRegexStr = '^$escaped\$';
      final regex = RegExp(globRegexStr, caseSensitive: false);
      if (regex.hasMatch(fileName) || regex.hasMatch(path)) {
        return true;
      }
    }
    return false;
  }

  /// Find files by name
  Future<List<String>> findFiles(String pattern, String directory) async {
    final command =
        'find ${escapeShellArg(directory)} -name ${escapeShellArg('*$pattern*')} -type f 2>/dev/null | head -50';
    final output = await _ssh.execute(command);

    if (output.isEmpty) {
      return [];
    }

    return output.split('\n').where((line) => line.isNotEmpty).toList();
  }
}

/// Search Service Provider
final searchServiceProvider = Provider<SearchService>((ref) {
  final ssh = ref.watch(sshServiceProvider);
  return SearchService(ssh);
});

/// Search Options Notifier
class SearchOptionsNotifier extends Notifier<SearchOptions> {
  @override
  SearchOptions build() => const SearchOptions();

  void toggleCaseSensitive() =>
      state = state.copyWith(isCaseSensitive: !state.isCaseSensitive);

  void toggleRegex() => state = state.copyWith(isRegex: !state.isRegex);

  void toggleWholeWord() =>
      state = state.copyWith(isWholeWord: !state.isWholeWord);

  void setIncludePattern(String pattern) =>
      state = state.copyWith(includePattern: pattern);

  void setExcludePattern(String pattern) =>
      state = state.copyWith(excludePattern: pattern);

  void setOptions(SearchOptions options) => state = options;

  void reset() => state = const SearchOptions();
}

/// Search Options Provider
final searchOptionsProvider =
    NotifierProvider<SearchOptionsNotifier, SearchOptions>(
  SearchOptionsNotifier.new,
);

/// Search Query Notifier
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

/// Search Query Provider
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Search Results Provider
final searchResultsProvider = FutureProvider<List<SearchResult>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final options = ref.watch(searchOptionsProvider);
  final projectPath = ref.watch(projectPathProvider);
  final currentDir = ref.watch(currentDirectoryProvider);
  final service = ref.watch(searchServiceProvider);

  if (query.isEmpty) return [];

  final searchDir = projectPath ?? currentDir;

  return service.search(query, searchDir, options);
});

