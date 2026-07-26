import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/terminal/terminal_session.dart';
import 'package:termux_flutter_ide/terminal/native_terminal_service.dart';
import 'pty_session_integration_test.dart';

void main() {
  group('Terminal Session Lifecycle Tests', () {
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

    test('reconnectSession closes previous session and opens a new PTY', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);
      final session = TerminalSession(id: 'reconnect_1', name: 'Reconnect Test');
      notifier.addSession(session);

      await notifier.connectSession(session, nativeServiceOverride: mockNativeService);
      expect(session.state, SessionState.connected);
      expect(session.nativeSessionId, equals('mock_pty_session_1'));

      await notifier.reconnectSession(session, nativeServiceOverride: mockNativeService);

      expect(session.state, SessionState.connected);
      expect(session.nativeSessionId, isNotNull);
    });

    test('closeAllSessions disposes and clears all sessions', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);

      await notifier.createSession(name: 'S1', nativeServiceOverride: mockNativeService);
      await notifier.createSession(name: 'S2', nativeServiceOverride: mockNativeService);

      expect(container.read(terminalSessionsProvider).sessions.length, equals(2));

      await notifier.closeAllSessions();

      expect(container.read(terminalSessionsProvider).sessions, isEmpty);
      expect(container.read(terminalSessionsProvider).activeSessionId, isNull);
    });

    test('selectSession updates active session ID', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);

      final id1 = await notifier.createSession(name: 'S1', nativeServiceOverride: mockNativeService);
      final id2 = await notifier.createSession(name: 'S2', nativeServiceOverride: mockNativeService);

      expect(container.read(terminalSessionsProvider).activeSessionId, equals(id2));

      notifier.selectSession(id1);
      expect(container.read(terminalSessionsProvider).activeSessionId, equals(id1));
    });
  });
}
