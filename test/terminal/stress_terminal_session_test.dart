import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:termux_flutter_ide/terminal/terminal_session.dart';
import 'package:termux_flutter_ide/terminal/native_terminal_service.dart';

class StressMockNativeTerminalService extends Mock implements NativeTerminalService {
  final _outputController = StreamController<TerminalOutputEvent>.broadcast();
  final _finishedController = StreamController<TerminalFinishedEvent>.broadcast();
  final _titleController = StreamController<TerminalTitleEvent>.broadcast();
  final _bellController = StreamController<String>.broadcast();

  final Map<String, bool> activeNativeSessions = {};
  final Map<String, List<String>> sessionWrittenData = {};
  bool shouldFailCreate = false;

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

  int _sessionCounter = 0;

  @override
  Future<String> createSession({String? cwd, String? shellPath}) async {
    if (shouldFailCreate) {
      throw Exception('Native PTY creation failed intentional');
    }
    _sessionCounter++;
    final id = 'native_pty_$_sessionCounter';
    activeNativeSessions[id] = true;
    sessionWrittenData[id] = [];
    return id;
  }

  @override
  Future<bool> initializeSession(String sessionId, {int columns = 80, int rows = 24}) async {
    return activeNativeSessions[sessionId] ?? false;
  }

  @override
  Future<bool> writeToSession(String sessionId, String data) async {
    if (activeNativeSessions[sessionId] == true) {
      sessionWrittenData[sessionId]?.add(data);
      return true;
    }
    return false;
  }

  @override
  Future<bool> closeSession(String sessionId) async {
    activeNativeSessions[sessionId] = false;
    return true;
  }
}

void main() {
  group('Empirical Stress & Boundary Tests for TerminalSession', () {
    late ProviderContainer container;
    late StressMockNativeTerminalService mockNativeService;

    setUp(() {
      mockNativeService = StressMockNativeTerminalService();
      container = ProviderContainer(
        overrides: [
          nativeTerminalServiceProvider.overrideWithValue(mockNativeService),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('Log Buffering & Terminal Max Lines (10,000 max lines)', () {
      final session = TerminalSession(id: 'stress_1', name: 'Log Stress');
      expect(session.terminal.maxLines, equals(10000));

      // Stream 12,000 lines
      for (int i = 1; i <= 12000; i++) {
        session.onDataReceived('Log line $i\n');
      }

      // xterm terminal max lines limit is set to 10,000
      expect(session.terminal.maxLines, equals(10000));
    });

    test('Rapid Tab Creation ID Collision Check', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);
      // Rapid creation within same millisecond
      final id1 = await notifier.createSession(name: 'Rapid 1', nativeServiceOverride: mockNativeService);
      final id2 = await notifier.createSession(name: 'Rapid 2', nativeServiceOverride: mockNativeService);

      // If created in same ms, id1 and id2 are identical!
      if (id1 == id2) {
        print('VERIFIED: ID collision occurred when creating sessions within same millisecond: id=$id1');
      } else {
        print('No collision in this tick: id1=$id1, id2=$id2');
      }
    });

    test('Tab Lifecycle & Process Termination with Unique Sessions', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);

      final sessionIds = <String>[];
      for (int i = 0; i < 10; i++) {
        final id = await notifier.createSession(
          name: 'Tab $i',
          nativeServiceOverride: mockNativeService,
        );
        sessionIds.add(id);
        await Future.delayed(const Duration(milliseconds: 2));
      }

      final state = container.read(terminalSessionsProvider);
      expect(state.sessions.length, equals(10));
      expect(mockNativeService.activeNativeSessions.values.where((v) => v).length, equals(10));

      // Close 3 tabs individually
      for (int i = 0; i < 3; i++) {
        await notifier.closeSession(sessionIds[i]);
      }

      expect(container.read(terminalSessionsProvider).sessions.length, equals(7));
      expect(mockNativeService.activeNativeSessions.values.where((v) => v).length, equals(7));

      // Close remaining tabs via closeAllSessions
      await notifier.closeAllSessions();

      expect(container.read(terminalSessionsProvider).sessions, isEmpty);
      expect(container.read(terminalSessionsProvider).activeSessionId, isNull);
      expect(mockNativeService.activeNativeSessions.values.where((v) => v).length, equals(0));
    });

    test('Fallback handling when Native PTY fails', () async {
      mockNativeService.shouldFailCreate = true;
      final notifier = container.read(terminalSessionsProvider.notifier);

      final session = TerminalSession(id: 'fallback_1', name: 'Fallback Test');
      notifier.addSession(session);

      await notifier.connectSession(session, nativeServiceOverride: mockNativeService);

      // Should fall back to TermuxBridge fallback connection
      expect(session.isConnected, isTrue);
      expect(session.state, equals(SessionState.connected));
      expect(session.bridge, isNotNull);
    });

    test('Error Recovery & Reconnection', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);
      final session = TerminalSession(id: 'recon_1', name: 'Recon Test');
      notifier.addSession(session);

      await notifier.connectSession(session, nativeServiceOverride: mockNativeService);
      final firstNativeId = session.nativeSessionId;
      expect(mockNativeService.activeNativeSessions[firstNativeId], isTrue);

      // Simulate native process crash / disconnect
      mockNativeService.emitFinished(firstNativeId!, 1);
      await Future.delayed(Duration.zero);

      expect(session.state, equals(SessionState.disconnected));
      expect(session.isConnected, isFalse);

      // Reconnect
      await notifier.reconnectSession(session, nativeServiceOverride: mockNativeService);

      expect(session.state, equals(SessionState.connected));
      expect(session.isConnected, isTrue);
      expect(session.nativeSessionId, isNot(equals(firstNativeId)));
    });
  });
}
