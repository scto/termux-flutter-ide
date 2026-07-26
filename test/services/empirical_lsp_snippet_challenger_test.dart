import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:termux_flutter_ide/services/lsp_service.dart';
import 'package:termux_flutter_ide/editor/completion/snippet_parser.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';

class MockSSHService extends Mock implements SSHService {}
class MockSSHClient extends Mock implements SSHClient {}
class MockSSHSession extends Mock implements SSHSession {}
class MockStreamSink extends Mock implements StreamSink<Uint8List> {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  group('Empirical LSP Service Stress Tests', () {
    late MockSSHService mockSSHService;
    late MockSSHClient mockSSHClient;
    late MockSSHSession mockSSHSession;
    late MockStreamSink mockStdin;
    late StreamController<Uint8List> stdoutController;
    late ProviderContainer container;
    late LspService lspService;
    late List<Uint8List> capturedStdinBytes;

    setUp(() {
      mockSSHService = MockSSHService();
      mockSSHClient = MockSSHClient();
      mockSSHSession = MockSSHSession();
      mockStdin = MockStreamSink();
      stdoutController = StreamController<Uint8List>.broadcast();
      capturedStdinBytes = [];

      when(() => mockSSHService.isConnected).thenReturn(true);
      when(() => mockSSHService.client).thenReturn(mockSSHClient);
      when(() => mockSSHClient.execute(any())).thenAnswer((_) async => mockSSHSession);
      when(() => mockSSHSession.stdout).thenAnswer((_) => stdoutController.stream);
      when(() => mockSSHSession.stdin).thenReturn(mockStdin);
      when(() => mockStdin.add(any())).thenAnswer((invocation) {
        final bytes = invocation.positionalArguments[0] as Uint8List;
        capturedStdinBytes.add(bytes);
      });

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

    test('LSP Framing: Multi-byte UTF-8 in stdout response', () async {
      final startFuture = lspService.start();
      await Future.delayed(Duration.zero);

      // Init responses
      const initResp1 = '{"jsonrpc":"2.0","id":1,"result":{}}';
      const initResp2 = '{"jsonrpc":"2.0","id":2,"result":{}}';
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${utf8.encode(initResp1).length}\r\n\r\n$initResp1')));
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${utf8.encode(initResp2).length}\r\n\r\n$initResp2')));
      await startFuture;

      final hoverFuture = lspService.getHover('/test/lib/main.dart', 5, 2);
      await Future.delayed(Duration.zero);

      // Hover response containing multi-byte UTF-8 characters (Chinese chars)
      const hoverBody = '{"jsonrpc":"2.0","id":3,"result":{"contents":{"kind":"markdown","value":"### 組件說明\\n這是一個 Flutter 測試組件 (Widget 🚀)"}}}';
      final hoverBytes = utf8.encode(hoverBody);
      final hoverHeader = 'Content-Length: ${hoverBytes.length}\r\n\r\n';

      stdoutController.add(Uint8List.fromList(utf8.encode(hoverHeader) + hoverBytes));

      final result = await hoverFuture;
      expect(result, isNotNull);
      expect(result!['contents']['value'], contains('Flutter 測試組件'));
    });

    test('LSP Framing: Multi-byte UTF-8 in outgoing request Content-Length header', () async {
      final startFuture = lspService.start();
      await Future.delayed(Duration.zero);

      const initResp1 = '{"jsonrpc":"2.0","id":1,"result":{}}';
      const initResp2 = '{"jsonrpc":"2.0","id":2,"result":{}}';
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${utf8.encode(initResp1).length}\r\n\r\n$initResp1')));
      stdoutController.add(Uint8List.fromList(utf8.encode('Content-Length: ${utf8.encode(initResp2).length}\r\n\r\n$initResp2')));
      await startFuture;

      capturedStdinBytes.clear();

      // Send notification with non-ASCII UTF-8 string
      await lspService.notifyDidOpen('/test/main.dart', '// 繁體中文測試代碼 🚀 Widget');

      expect(capturedStdinBytes.isNotEmpty, isTrue);
      final sentPayload = utf8.decode(capturedStdinBytes.last);
      
      final headerMatch = RegExp(r'Content-Length: (\d+)\r\n\r\n').firstMatch(sentPayload);
      expect(headerMatch, isNotNull);
      final declaredLength = int.parse(headerMatch!.group(1)!);

      final bodyString = sentPayload.substring(headerMatch.end);
      final actualByteLength = utf8.encode(bodyString).length;

      print('Outgoing Notification check: declared Content-Length = $declaredLength, actual byte length = $actualByteLength, string length = ${bodyString.length}');
      expect(declaredLength, equals(actualByteLength), reason: 'Content-Length header MUST match UTF-8 byte length, not Dart String length');
    });

    test('LSP Framing: Multiple messages in single TCP chunk', () async {
      final startFuture = lspService.start();
      await Future.delayed(Duration.zero);

      const initResp1 = '{"jsonrpc":"2.0","id":1,"result":{}}';
      const initResp2 = '{"jsonrpc":"2.0","id":2,"result":{}}';
      
      // Combine 2 responses into a single Uint8List chunk
      final combined = 'Content-Length: ${initResp1.length}\r\n\r\n$initResp1'
                       'Content-Length: ${initResp2.length}\r\n\r\n$initResp2';
      stdoutController.add(Uint8List.fromList(utf8.encode(combined)));

      await startFuture;
      expect(lspService.isStarted, isTrue);
    });

    test('LSP Framing: Message split across two TCP chunks', () async {
      final startFuture = lspService.start();
      await Future.delayed(Duration.zero);

      const initResp1 = '{"jsonrpc":"2.0","id":1,"result":{}}';
      const initResp2 = '{"jsonrpc":"2.0","id":2,"result":{}}';

      final fullChunk1 = 'Content-Length: ${initResp1.length}\r\n\r\n$initResp1';
      stdoutController.add(Uint8List.fromList(utf8.encode(fullChunk1)));

      final fullChunk2 = 'Content-Length: ${initResp2.length}\r\n\r\n$initResp2';
      final splitPartA = fullChunk2.substring(0, 25);
      final splitPartB = fullChunk2.substring(25);

      stdoutController.add(Uint8List.fromList(utf8.encode(splitPartA)));
      await Future.delayed(const Duration(milliseconds: 10));
      stdoutController.add(Uint8List.fromList(utf8.encode(splitPartB)));

      await startFuture;
      expect(lspService.isStarted, isTrue);
    });
  });

  group('Empirical SnippetParser Stress Tests', () {
    test('Nested placeholders: \${1:child_\${2:default}}', () {
      final res = SnippetParser.expand(r'${1:child_${2:default}}');
      print('Nested snippet expansion res: $res');
      expect(res.cleanText, equals('child_default'));
      expect(res.selectionStart, equals(0));
      expect(res.selectionEnd, equals(13));
    });

    test('Nested placeholders targeting child: \$0 \${1:\${2:target}}', () {
      // Here positiveIndices = [1, 2]. Target is 1.
      final res = SnippetParser.expand(r'$0 ${1:${2:target}}');
      print('Targeting child snippet res: $res');
      expect(res.cleanText, equals(' target'));
      expect(res.selectionStart, equals(1));
      expect(res.selectionEnd, equals(7));
    });

    test('Missing tabstops / unindexed placeholders', () {
      final res = SnippetParser.expand('SimpleText()');
      expect(res.cleanText, equals('SimpleText()'));
      expect(res.selectionStart, equals(12));
      expect(res.selectionEnd, equals(12));
    });

    test('Zero-length selection: Container(child: \$1);', () {
      final res = SnippetParser.expand('Container(child: \$1);');
      expect(res.cleanText, equals('Container(child: );'));
      expect(res.selectionStart, equals(17));
      expect(res.selectionEnd, equals(17));
    });

    test('Choice placeholders: \${1|red,green,blue|}', () {
      final res = SnippetParser.expand(r'Color(${1|red,green,blue|})');
      expect(res.cleanText, equals('Color(red)'));
      expect(res.selectionStart, equals(6));
      expect(res.selectionEnd, equals(9));
    });

    test('Escaped syntax: \\\$1 and \\\\', () {
      final res = SnippetParser.expand(r'\$1 \\');
      expect(res.cleanText, equals(r'$1 \'));
    });
  });
}
