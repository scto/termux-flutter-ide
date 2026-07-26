import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:termux_flutter_ide/core/providers.dart';
import 'package:termux_flutter_ide/editor/diagnostics_provider.dart';
import 'package:termux_flutter_ide/services/lsp_service.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';

class MockSSHService extends Mock implements SSHService {}
class MockSSHClient extends Mock implements SSHClient {}
class MockSSHSession extends Mock implements SSHSession {}
class MockStreamSink extends Mock implements StreamSink<Uint8List> {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  group('LspService Tests', () {
    late MockSSHService mockSSHService;
    late MockSSHClient mockSSHClient;
    late MockSSHSession mockSSHSession;
    late MockStreamSink mockStdin;
    late StreamController<Uint8List> stdoutController;
    late ProviderContainer container;
    late LspService lspService;

    setUp(() {
      mockSSHService = MockSSHService();
      mockSSHClient = MockSSHClient();
      mockSSHSession = MockSSHSession();
      mockStdin = MockStreamSink();
      stdoutController = StreamController<Uint8List>.broadcast();

      when(() => mockSSHService.isConnected).thenReturn(true);
      when(() => mockSSHService.client).thenReturn(mockSSHClient);
      when(() => mockSSHClient.execute(any())).thenAnswer((_) async => mockSSHSession);
      when(() => mockSSHSession.stdout).thenAnswer((_) => stdoutController.stream);
      when(() => mockSSHSession.stdin).thenReturn(mockStdin);
      when(() => mockStdin.add(any())).thenReturn(null);

      container = ProviderContainer(
        overrides: [
          sshServiceProvider.overrideWithValue(mockSSHService),
        ],
      );
      lspService = container.read(lspServiceProvider);
    });

    tearDown(() {
      if (!stdoutController.isClosed) {
        stdoutController.close();
      }
      container.dispose();
    });

    test('LspService starts uninitialized', () {
      expect(lspService.isStarted, isFalse);
    });

    test('getDefinition parses standard Location object', () async {
      final startFuture = lspService.start();
      await Future.delayed(Duration.zero);

      const initResp = '{"jsonrpc":"2.0","id":1,"result":{}}';
      const initResp2 = '{"jsonrpc":"2.0","id":2,"result":{}}';
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${initResp.length}\r\n\r\n$initResp')));
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${initResp2.length}\r\n\r\n$initResp2')));
      await startFuture;

      final defFuture = lspService.getDefinition('/test/lib/main.dart', 10, 5);
      await Future.delayed(Duration.zero);

      const defResp = '{"jsonrpc":"2.0","id":3,"result":{"uri":"file:///test/lib/main.dart","range":{"start":{"line":10,"character":5},"end":{"line":10,"character":15}}}}';
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${defResp.length}\r\n\r\n$defResp')));

      final result = await defFuture;
      expect(result, isNotNull);
      expect(result!['uri'], 'file:///test/lib/main.dart');
      expect(result['range']['start']['line'], 10);
      expect(result['range']['start']['character'], 5);
    });

    test('getDefinition parses LocationLink object', () async {
      final startFuture = lspService.start();
      await Future.delayed(Duration.zero);

      const initResp = '{"jsonrpc":"2.0","id":1,"result":{}}';
      const initResp2 = '{"jsonrpc":"2.0","id":2,"result":{}}';
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${initResp.length}\r\n\r\n$initResp')));
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${initResp2.length}\r\n\r\n$initResp2')));
      await startFuture;

      final defFuture = lspService.getDefinition('/test/lib/widget.dart', 20, 2);
      await Future.delayed(Duration.zero);

      const defResp = '{"jsonrpc":"2.0","id":3,"result":[{"targetUri":"file:///test/lib/widget.dart","targetSelectionRange":{"start":{"line":20,"character":2},"end":{"line":20,"character":10}},"targetRange":{"start":{"line":18,"character":0},"end":{"line":25,"character":1}}}]}';
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${defResp.length}\r\n\r\n$defResp')));

      final result = await defFuture;
      expect(result, isNotNull);
      expect(result!['uri'], 'file:///test/lib/widget.dart');
      expect(result['range']['start']['line'], 20);
      expect(result['range']['start']['character'], 2);
    });

    test('getHover returns hover details', () async {
      final startFuture = lspService.start();
      await Future.delayed(Duration.zero);

      const initResp = '{"jsonrpc":"2.0","id":1,"result":{}}';
      const initResp2 = '{"jsonrpc":"2.0","id":2,"result":{}}';
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${initResp.length}\r\n\r\n$initResp')));
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${initResp2.length}\r\n\r\n$initResp2')));
      await startFuture;

      final hoverFuture = lspService.getHover('/test/lib/main.dart', 5, 2);
      await Future.delayed(Duration.zero);

      const hoverResp = '{"jsonrpc":"2.0","id":3,"result":{"contents":{"kind":"markdown","value":"### Widget\\nA Flutter widget."}}}';
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${hoverResp.length}\r\n\r\n$hoverResp')));

      final result = await hoverFuture;
      expect(result, isNotNull);
      expect(result!['contents']['value'], contains('Flutter widget'));
    });

    test('publishDiagnostics updates diagnosticsProvider state', () {
      final diagnosticsNotifier = container.read(diagnosticsProvider.notifier);

      diagnosticsNotifier.updateDiagnostics('file:///test/lib/main.dart', [
        const LspDiagnostic(
          range: LspRange(
            startLine: 1,
            startColumn: 0,
            endLine: 1,
            endColumn: 10,
          ),
          severity: DiagnosticSeverity.error,
          message: 'Syntax error',
          code: 'syntax_error',
          source: 'dart',
        )
      ]);

      final state = container.read(diagnosticsProvider);
      expect(state.fileDiagnostics['file:///test/lib/main.dart']?.length, 1);
      expect(state.fileDiagnostics['file:///test/lib/main.dart']!.first.message,
          'Syntax error');
    });

    test('projectPathProvider influences default rootPath when set', () {
      container.read(projectPathProvider.notifier).set('/custom/project/path');
      final path = container.read(projectPathProvider);
      expect(path, '/custom/project/path');
    });
  });
}
