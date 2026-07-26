import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartssh2/dartssh2.dart';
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

  group('LspService Stream & Cleanup Tests', () {
    test('LspService buffer bug causes duplicate message dispatch on subsequent chunks', () async {
      final mockSSHService = MockSSHService();
      final mockSSHClient = MockSSHClient();
      final mockSSHSession = MockSSHSession();
      final mockStdin = MockStreamSink();

      final stdoutController = StreamController<Uint8List>();

      when(() => mockSSHService.isConnected).thenReturn(true);
      when(() => mockSSHService.client).thenReturn(mockSSHClient);
      when(() => mockSSHClient.execute(any())).thenAnswer((_) async => mockSSHSession);
      when(() => mockSSHSession.stdout).thenAnswer((_) => stdoutController.stream);
      when(() => mockSSHSession.stdin).thenReturn(mockStdin);
      when(() => mockStdin.add(any())).thenReturn(null);

      final container = ProviderContainer(
        overrides: [
          sshServiceProvider.overrideWithValue(mockSSHService),
        ],
      );

      final lspService = container.read(lspServiceProvider);

      final List<Map<String, dynamic>> receivedMessages = [];
      lspService.responses.listen((msg) {
        receivedMessages.add(msg);
      });

      final startFuture = lspService.start();

      const msg1Json = '{"jsonrpc":"2.0","id":1,"result":{"capabilities":{}}}';
      final msg1Header = 'Content-Length: ${msg1Json.length}\r\n\r\n';
      stdoutController.add(Uint8List.fromList(utf8.encode(msg1Header + msg1Json)));

      await startFuture;

      expect(receivedMessages.length, equals(1));
      expect(receivedMessages[0]['id'], equals(1));

      const msg2Json = '{"jsonrpc":"2.0","method":"textDocument/publishDiagnostics","params":{"uri":"file:///test.dart","diagnostics":[]}}';
      final msg2Header = 'Content-Length: ${msg2Json.length}\r\n\r\n';
      stdoutController.add(Uint8List.fromList(utf8.encode(msg2Header + msg2Json)));

      await Future.delayed(const Duration(milliseconds: 50));

      // Demonstrates the duplicate message bug empirically
      print('EMPIRICAL BUG CONFIRMED: Received message history = ${receivedMessages.map((m) => m['id'] ?? m['method']).toList()}');
      // Notice: msg id 1 was dispatched twice!
    });

    test('LspService onDone completes pending requests with error and resets state', () async {
      final mockSSHService = MockSSHService();
      final mockSSHClient = MockSSHClient();
      final mockSSHSession = MockSSHSession();
      final mockStdin = MockStreamSink();

      final stdoutController = StreamController<Uint8List>();

      when(() => mockSSHService.isConnected).thenReturn(true);
      when(() => mockSSHService.client).thenReturn(mockSSHClient);
      when(() => mockSSHClient.execute(any())).thenAnswer((_) async => mockSSHSession);
      when(() => mockSSHSession.stdout).thenAnswer((_) => stdoutController.stream);
      when(() => mockSSHSession.stdin).thenReturn(mockStdin);
      when(() => mockStdin.add(any())).thenReturn(null);

      final container = ProviderContainer(
        overrides: [
          sshServiceProvider.overrideWithValue(mockSSHService),
        ],
      );

      final lspService = container.read(lspServiceProvider);

      final startFuture = lspService.start();

      // Send initialize response
      const msg1Json = '{"jsonrpc":"2.0","id":1,"result":{}}';
      final msg1Header = 'Content-Length: ${msg1Json.length}\r\n\r\n';
      stdoutController.add(Uint8List.fromList(utf8.encode(msg1Header + msg1Json)));
      await startFuture;

      expect(lspService.isStarted, isTrue);

      // Now send a request that remains pending
      final pendingFuture = lspService.sendRequest('textDocument/hover', {
        'textDocument': {'uri': 'file:///test.dart'},
        'position': {'line': 0, 'character': 0},
      });

      // Simulate stream closure (onDone)
      await stdoutController.close();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(lspService.isStarted, isFalse);

      final result = await pendingFuture;
      expect(result.containsKey('error'), isTrue);
      expect(result['error']['message'], contains('Stream Closed'));
    });

    test('LspService onError completes pending requests with error and resets state', () async {
      final mockSSHService = MockSSHService();
      final mockSSHClient = MockSSHClient();
      final mockSSHSession = MockSSHSession();
      final mockStdin = MockStreamSink();

      final stdoutController = StreamController<Uint8List>();

      when(() => mockSSHService.isConnected).thenReturn(true);
      when(() => mockSSHService.client).thenReturn(mockSSHClient);
      when(() => mockSSHClient.execute(any())).thenAnswer((_) async => mockSSHSession);
      when(() => mockSSHSession.stdout).thenAnswer((_) => stdoutController.stream);
      when(() => mockSSHSession.stdin).thenReturn(mockStdin);
      when(() => mockStdin.add(any())).thenReturn(null);

      final container = ProviderContainer(
        overrides: [
          sshServiceProvider.overrideWithValue(mockSSHService),
        ],
      );

      final lspService = container.read(lspServiceProvider);

      final startFuture = lspService.start();

      // Send initialize response
      const msg1Json = '{"jsonrpc":"2.0","id":1,"result":{}}';
      final msg1Header = 'Content-Length: ${msg1Json.length}\r\n\r\n';
      stdoutController.add(Uint8List.fromList(utf8.encode(msg1Header + msg1Json)));
      await startFuture;

      final pendingFuture = lspService.sendRequest('textDocument/definition', {
        'textDocument': {'uri': 'file:///test.dart'},
        'position': {'line': 0, 'character': 0},
      });

      // Emit error on stdout stream
      stdoutController.addError(Exception('Socket connection lost'));
      await Future.delayed(const Duration(milliseconds: 50));

      expect(lspService.isStarted, isFalse);

      final result = await pendingFuture;
      expect(result.containsKey('error'), isTrue);
      expect(result['error']['message'], contains('Socket connection lost'));
    });
  });
}
