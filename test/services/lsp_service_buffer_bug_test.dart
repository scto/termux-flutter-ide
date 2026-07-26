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

  test('LspService buffer processing does not duplicate previous messages across chunks', () async {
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

    expect(receivedMessages.length, equals(2));
    expect(receivedMessages[0]['id'], equals(1));
    expect(receivedMessages[1]['method'], equals('textDocument/publishDiagnostics'));

    await stdoutController.close();
    container.dispose();
  });
}
