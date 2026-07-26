import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:termux_flutter_ide/services/lsp_service.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';
import 'package:termux_flutter_ide/editor/completion/snippet_parser.dart';

class MockSSHService extends Mock implements SSHService {}
class MockSSHClient extends Mock implements SSHClient {}
class MockSSHSession extends Mock implements SSHSession {}
class MockStreamSink extends Mock implements StreamSink<Uint8List> {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  group('Empirical Challenger M3 R2.1 Stress Harness', () {
    test('STRESS-1: LspService handles fragmented Content-Length header across multiple chunks', () async {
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

      // Chunk 1: Partial Content-Length header
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Len')));
      await Future.delayed(const Duration(milliseconds: 10));
      expect(receivedMessages.length, equals(0));

      // Chunk 2: Rest of header and part of payload
      const jsonStr = '{"jsonrpc":"2.0","id":1,"result":{"capabilities":{}}}';
      final fullFrame = 'gth: ${jsonStr.length}\r\n\r\n${jsonStr.substring(0, 10)}';
      stdoutController.add(Uint8List.fromList(utf8.encode(fullFrame)));
      await Future.delayed(const Duration(milliseconds: 10));
      expect(receivedMessages.length, equals(0));

      // Chunk 3: Rest of payload
      stdoutController.add(Uint8List.fromList(utf8.encode(jsonStr.substring(10))));
      await startFuture;

      expect(receivedMessages.length, equals(1));
      expect(receivedMessages[0]['id'], equals(1));

      await stdoutController.close();
      container.dispose();
    });

    test('STRESS-2: LspService handles concatenated frames in a single chunk', () async {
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

      const f1 = '{"jsonrpc":"2.0","id":1,"result":{}}';
      const f2 = '{"jsonrpc":"2.0","method":"textDocument/publishDiagnostics","params":{"uri":"file:///a.dart","diagnostics":[]}}';

      final combined = 'Content-Length: ${f1.length}\r\n\r\n$f1'
          'Content-Length: ${f2.length}\r\n\r\n$f2';

      stdoutController.add(Uint8List.fromList(utf8.encode(combined)));
      await startFuture;
      await Future.delayed(const Duration(milliseconds: 20));

      expect(receivedMessages.length, equals(2));
      expect(receivedMessages[0]['id'], equals(1));
      expect(receivedMessages[1]['method'], equals('textDocument/publishDiagnostics'));

      await stdoutController.close();
      container.dispose();
    });

    test('STRESS-3: SnippetParser handles choices and nested placeholders correctly', () {
      const input = r'${1|one,two|} child: ${2:Container()}';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals('one child: Container()'));
      expect(result.selectionStart, equals(0));
      expect(result.selectionEnd, equals(3));
    });
  });
}
