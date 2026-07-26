import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:termux_flutter_ide/terminal/terminal_session.dart';
import 'package:termux_flutter_ide/terminal/native_terminal_service.dart';

class MockNativeTerminalService extends Mock implements NativeTerminalService {
  final _outputController = StreamController<TerminalOutputEvent>.broadcast();
  final _finishedController = StreamController<TerminalFinishedEvent>.broadcast();
  final _titleController = StreamController<TerminalTitleEvent>.broadcast();
  final _bellController = StreamController<String>.broadcast();

  final List<String> writtenData = [];
  bool isClosed = false;

  @override
  Stream<TerminalOutputEvent> get onOutput => _outputController.stream;

  @override
  Stream<TerminalFinishedEvent> get onSessionFinished => _finishedController.stream;

  @override
  Stream<TerminalTitleEvent> get onTitleChanged => _titleController.stream;

  @override
  Stream<String> get onBell => _bellController.stream;

  void emitOutput(String sessionId, String text) {
    _outputController.add(TerminalOutputEvent(sessionId, text));
  }

  void emitFinished(String sessionId, int code) {
    _finishedController.add(TerminalFinishedEvent(sessionId, code));
  }

  @override
  Future<String> createSession({String? cwd, String? shellPath}) async {
    return 'mock_pty_session_1';
  }

  @override
  Future<bool> initializeSession(String sessionId, {int columns = 80, int rows = 24}) async {
    return true;
  }

  @override
  Future<bool> writeToSession(String sessionId, String data) async {
    writtenData.add(data);
    return true;
  }

  @override
  Future<bool> closeSession(String sessionId) async {
    isClosed = true;
    return true;
  }
}

void main() {
  group('PTY Terminal Session Integration Tests', () {
    late ProviderContainer container;
    late MockNativeTerminalService mockNativeService;

    setUp(() {
      mockNativeService = MockNativeTerminalService();
      container = ProviderContainer(
        overrides: [
          nativeTerminalServiceProvider.overrideWithValue(mockNativeService),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('connectSession wires NativeTerminalService PTY correctly', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);
      final session = TerminalSession(
        id: 'sess_1',
        name: 'PTY Test',
        initialDirectory: '/data/data/com.termux/files/home',
      );

      notifier.addSession(session);
      await notifier.connectSession(session, nativeServiceOverride: mockNativeService);

      expect(session.state, SessionState.connected);
      expect(session.isConnected, isTrue);
      expect(session.nativeSessionId, equals('mock_pty_session_1'));

      // Test PTY Output Stream Forwarding
      String? receivedData;
      session.dataStream.listen((data) {
        receivedData = data;
      });

      mockNativeService.emitOutput('mock_pty_session_1', 'Hello from PTY\n');
      await Future.delayed(Duration.zero);

      expect(receivedData, equals('Hello from PTY\n'));

      // Test User Input -> PTY Stdin Write
      await session.write('flutter doctor\n');
      expect(mockNativeService.writtenData, contains('flutter doctor\n'));
    });

    test('Session finish event transitions state to disconnected', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);
      final session = TerminalSession(id: 'sess_2', name: 'Exit Test');
      notifier.addSession(session);

      await notifier.connectSession(session, nativeServiceOverride: mockNativeService);
      expect(session.state, SessionState.connected);

      mockNativeService.emitFinished('mock_pty_session_1', 0);
      await Future.delayed(Duration.zero);

      expect(session.state, SessionState.disconnected);
      expect(session.isConnected, isFalse);
    });

    test('closeSession cleans up PTY native process', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);
      final sessionId = await notifier.createSession(
        name: 'Cleanup Test',
        nativeServiceOverride: mockNativeService,
      );

      expect(mockNativeService.isClosed, isFalse);

      await notifier.closeSession(sessionId);

      expect(mockNativeService.isClosed, isTrue);
      expect(container.read(terminalSessionsProvider).sessions, isEmpty);
    });
  });
}
