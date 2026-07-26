import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:convert';
import 'package:dartssh2/dartssh2.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../termux/ssh_service.dart';
import '../editor/diagnostics_provider.dart';
import '../termux/termux_paths.dart';
import '../core/providers.dart';

class LspService {
  final Ref ref;
  SSHClient? _client;
  SSHSession? _session;
  int _requestId = 0;
  bool _isStarted = false;
  bool get isStarted => _isStarted;
  String? _currentRootPath;
  String? get currentRootPath => _currentRootPath;
  final Map<int, Completer<Map<String, dynamic>>> _pendingRequests = {};

  final _responseController =
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get responses => _responseController.stream;

  LspService(this.ref);

  String _pathToUri(String path) {
    if (path.startsWith('file://')) return path;
    return Uri.file(path).toString();
  }

  Future<bool> start({String? rootPath}) async {
    final effectiveRootPath =
        rootPath ?? ref.read(projectPathProvider) ?? TermuxPaths.home;

    if (_isStarted) {
      if (_currentRootPath == effectiveRootPath) {
        return true;
      }
      stop();
    }

    final rootUri = _pathToUri(effectiveRootPath);

    final ssh = ref.read(sshServiceProvider);
    if (!ssh.isConnected) {
      await ssh.connect();
    }

    if (!ssh.isConnected) return false;
    _client = ssh.client;

    try {
      _session = await _client!.execute(
          '${TermuxPaths.dartExecutable} ${TermuxPaths.analysisServerSnapshot} --lsp');
      _isStarted = true;
    } catch (e) {
      debugPrint('LSP Start Error: $e');
      return false;
    }

    // Listen to output
    _listenToOutput();

    final folderName = effectiveRootPath
        .split('/')
        .where((s) => s.isNotEmpty)
        .lastOrNull ??
        'root';

    // Send initialize
    await sendRequest('initialize', {
      'processId': null,
      'rootPath': effectiveRootPath,
      'rootUri': rootUri,
      'workspaceFolders': [
        {
          'name': folderName,
          'uri': rootUri,
        }
      ],
      'capabilities': {
        'textDocument': {
          'completion': {
            'completionItem': {'snippetSupport': true}
          },
          'hover': {
            'contentFormat': ['markdown', 'plaintext']
          }
        }
      },
    });

    await sendRequest('initialized', {});
    _currentRootPath = effectiveRootPath;

    return true;
  }

  void _resetState([String? reason]) {
    _isStarted = false;
    _currentRootPath = null;
    _session = null;
    _client = null;
    final pending =
        Map<int, Completer<Map<String, dynamic>>>.from(_pendingRequests);
    _pendingRequests.clear();
    for (final completer in pending.values) {
      if (!completer.isCompleted) {
        completer.complete({
          'error': {'message': reason ?? 'LSP connection closed'}
        });
      }
    }
  }

  void _listenToOutput() {
    final List<int> buffer = [];
    _session?.stdout.cast<List<int>>().listen(
      (data) {
        buffer.addAll(data);
        _processByteBuffer(buffer);
      },
      onError: (e) {
        debugPrint('LSP Output Error: $e');
        _resetState('LSP Output Error: $e');
      },
      onDone: () {
        debugPrint('LSP Output Stream Closed');
        _resetState('LSP Stream Closed');
      },
    );
  }

  void _processByteBuffer(List<int> buffer) {
    while (true) {
      final delimiterIndex = _indexOfSequence(buffer, [13, 10, 13, 10]);
      if (delimiterIndex == -1) break;

      final headerBytes = buffer.sublist(0, delimiterIndex);
      final headerStr = ascii.decode(headerBytes, allowInvalid: true);
      final match = RegExp(r'Content-Length:\s*(\d+)', caseSensitive: false)
          .firstMatch(headerStr);
      if (match == null) {
        buffer.removeRange(0, delimiterIndex + 4);
        continue;
      }

      final length = int.parse(match.group(1)!);
      final startIndex = delimiterIndex + 4;
      if (buffer.length < startIndex + length) {
        break;
      }

      final bodyBytes = buffer.sublist(startIndex, startIndex + length);
      try {
        final jsonStr = utf8.decode(bodyBytes);
        final json = jsonDecode(jsonStr);
        if (json is Map<String, dynamic>) {
          _handleMessage(json);
        }
      } catch (e) {
        debugPrint('LSP Decode Error: $e');
      }
      buffer.removeRange(0, startIndex + length);
    }
  }

  int _indexOfSequence(List<int> data, List<int> seq) {
    for (int i = 0; i <= data.length - seq.length; i++) {
      bool match = true;
      for (int j = 0; j < seq.length; j++) {
        if (data[i + j] != seq[j]) {
          match = false;
          break;
        }
      }
      if (match) return i;
    }
    return -1;
  }

  void _handleMessage(Map<String, dynamic> json) {
    if (json.containsKey('id')) {
      final id = json['id'];
      if (_pendingRequests.containsKey(id)) {
        _pendingRequests[id]!.complete(json);
        _pendingRequests.remove(id);
      }
    }

    // Handle notifications
    if (json.containsKey('method')) {
      final method = json['method'];
      if (method == 'textDocument/publishDiagnostics') {
        _handleDiagnostics(json['params']);
      }
    }

    _responseController.add(json);
  }

  void _handleDiagnostics(Map<String, dynamic> params) {
    final uri = params['uri'] as String;
    final diagnosticsJson = params['diagnostics'] as List;
    final diagnostics = diagnosticsJson
        .map((j) => LspDiagnostic.fromJson(j as Map<String, dynamic>))
        .toList();

    ref.read(diagnosticsProvider.notifier).updateDiagnostics(uri, diagnostics);
  }

  Future<Map<String, dynamic>> sendRequest(
      String method, Map<String, dynamic> params) async {
    final id = ++_requestId;
    final completer = Completer<Map<String, dynamic>>();
    _pendingRequests[id] = completer;

    final request = jsonEncode({
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': params,
    });

    final bodyBytes = utf8.encode(request);
    final contentLength = utf8.encode(request).length;
    final header = 'Content-Length: $contentLength\r\n\r\n';
    final payload = Uint8List.fromList([...utf8.encode(header), ...bodyBytes]);
    _session?.stdin.add(payload);

    // Special case for notifications (no response expected)
    if (method == 'initialized' || method.startsWith(r'$/')) {
      _pendingRequests.remove(id);
      return {};
    }

    return completer.future.timeout(const Duration(seconds: 5), onTimeout: () {
      _pendingRequests.remove(id);
      return {
        'error': {'message': 'Request timeout'}
      };
    });
  }

  Future<void> notifyDidOpen(String filePath, String content) async {
    await sendNotification('textDocument/didOpen', {
      'textDocument': {
        'uri': _pathToUri(filePath),
        'languageId': 'dart',
        'version': 1,
        'text': content,
      },
    });
  }

  Future<void> notifyDidChange(String filePath, String content) async {
    await sendNotification('textDocument/didChange', {
      'textDocument': {
        'uri': _pathToUri(filePath),
        'version': DateTime.now().millisecondsSinceEpoch,
      },
      'contentChanges': [
        {'text': content},
      ],
    });
  }

  Future<Map<String, dynamic>> sendNotification(
      String method, Map<String, dynamic> params) async {
    final request = jsonEncode({
      'jsonrpc': '2.0',
      'method': method,
      'params': params,
    });

    final bodyBytes = utf8.encode(request);
    final contentLength = utf8.encode(request).length;
    final header = 'Content-Length: $contentLength\r\n\r\n';
    final payload = Uint8List.fromList([...utf8.encode(header), ...bodyBytes]);
    _session?.stdin.add(payload);
    return {};
  }

  Future<Map<String, dynamic>?> getHover(
      String filePath, int line, int column) async {
    final uri = _pathToUri(filePath);
    final response = await sendRequest('textDocument/hover', {
      'textDocument': {'uri': uri},
      'position': {'line': line, 'character': column},
    });

    if (response.containsKey('result')) {
      final result = response['result'];
      if (result is Map) {
        return result as Map<String, dynamic>;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> getDefinition(
      String filePath, int line, int column) async {
    final uri = _pathToUri(filePath);
    final response = await sendRequest('textDocument/definition', {
      'textDocument': {'uri': uri},
      'position': {'line': line, 'character': column},
    });

    if (response.containsKey('result')) {
      final result = response['result'];
      if (result == null) return null;

      Map<String, dynamic>? rawLoc;
      if (result is List && result.isNotEmpty) {
        rawLoc = result.first as Map<String, dynamic>;
      } else if (result is Map) {
        rawLoc = result as Map<String, dynamic>;
      }

      if (rawLoc != null) {
        final targetUri = (rawLoc['targetUri'] ?? rawLoc['uri']) as String?;
        final targetRange = (rawLoc['targetSelectionRange'] ??
            rawLoc['targetRange'] ??
            rawLoc['range']) as Map<String, dynamic>?;

        if (targetUri != null && targetRange != null) {
          return {
            ...rawLoc,
            'uri': targetUri,
            'range': targetRange,
          };
        }
      }
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getReferences(
      String filePath, int line, int column) async {
    final uri = _pathToUri(filePath);
    final response = await sendRequest('textDocument/references', {
      'textDocument': {'uri': uri},
      'position': {'line': line, 'character': column},
      'context': {'includeDeclaration': true},
    });

    if (response.containsKey('result')) {
      final result = response['result'];
      if (result is List) {
        return result.cast<Map<String, dynamic>>();
      }
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getCompletions(
      String filePath, int line, int column) async {
    final uri = _pathToUri(filePath);
    final response = await sendRequest('textDocument/completion', {
      'textDocument': {'uri': uri},
      'position': {'line': line, 'character': column},
    });

    if (response.containsKey('result')) {
      final result = response['result'];
      if (result is List) {
        return result.cast<Map<String, dynamic>>();
      } else if (result is Map && result.containsKey('items')) {
        return (result['items'] as List).cast<Map<String, dynamic>>();
      }
    }
    return [];
  }

  Future<String?> formatDocument(String filePath) async {
    final uri = _pathToUri(filePath);
    final response = await sendRequest('textDocument/formatting', {
      'textDocument': {'uri': uri},
      'options': {
        'tabSize': 2,
        'insertSpaces': true,
      },
    });

    if (response.containsKey('result')) {
      final result = response['result'];
      if (result is List && result.isNotEmpty) {
        return result.first['newText'] as String;
      }
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getCodeActions(String filePath, int line,
      int column, List<LspDiagnostic> diagnostics) async {
    final uri = _pathToUri(filePath);
    final response = await sendRequest('textDocument/codeAction', {
      'textDocument': {'uri': uri},
      'range': {
        'start': {'line': line, 'character': column},
        'end': {'line': line, 'character': column},
      },
      'context': {
        'diagnostics': diagnostics
            .map((d) => {
                  'range': {
                    'start': {
                      'line': d.range.startLine,
                      'character': d.range.startColumn
                    },
                    'end': {
                      'line': d.range.endLine,
                      'character': d.range.endColumn
                    },
                  },
                  'severity': _severityToInt(d.severity),
                  'message': d.message,
                  'code': d.code,
                  'source': d.source,
                })
            .toList(),
      },
    });

    if (response.containsKey('result')) {
      final result = response['result'];
      if (result is List) {
        return result.cast<Map<String, dynamic>>();
      }
    }
    return [];
  }

  int _severityToInt(DiagnosticSeverity severity) {
    switch (severity) {
      case DiagnosticSeverity.error:
        return 1;
      case DiagnosticSeverity.warning:
        return 2;
      case DiagnosticSeverity.information:
        return 3;
      case DiagnosticSeverity.hint:
        return 4;
    }
  }

  /// Rename Symbol
  Future<Map<String, dynamic>?> renameSymbol(
      String filePath, int line, int column, String newName) async {
    final uri = _pathToUri(filePath);
    final response = await sendRequest('textDocument/rename', {
      'textDocument': {'uri': uri},
      'position': {'line': line, 'character': column},
      'newName': newName,
    });

    if (response.containsKey('result')) {
      return response['result'] as Map<String, dynamic>?;
    }
    return null;
  }

  /// Workspace Symbol Search
  Future<List<Map<String, dynamic>>> workspaceSymbol(String query) async {
    final response = await sendRequest('workspace/symbol', {
      'query': query,
    });

    if (response.containsKey('result')) {
      final result = response['result'];
      if (result is List) {
        return result.cast<Map<String, dynamic>>();
      }
    }
    return [];
  }

  void stop() {
    _session?.close();
    _resetState('LSP Stopped');
  }
}

final lspServiceProvider = Provider<LspService>((ref) => LspService(ref));
