import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/terminal/terminal_widget.dart';
import 'package:termux_flutter_ide/terminal/terminal_session.dart';
import 'package:termux_flutter_ide/terminal/native_terminal_service.dart';
import 'package:termux_flutter_ide/termux/termux_providers.dart';
import 'package:termux_flutter_ide/core/providers.dart';

// Mock TerminalSessionNotifier that doesn't connect to SSH
class MockTerminalSessionNotifier extends TerminalSessionNotifier {
  @override
  Future<String> createSession({
    String? name,
    String? initialDirectory,
    NativeTerminalService? nativeServiceOverride,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final session = TerminalSession(
      id: id,
      name: name ?? 'Session ${state.sessions.length + 1}',
      initialDirectory: initialDirectory,
    );
    session.state = SessionState.connected;
    state = state.copyWith(
      sessions: [...state.sessions, session],
      activeSessionId: id,
    );
    return id;
  }

  @override
  Future<void> connectSession(
    TerminalSession session, {
    NativeTerminalService? nativeServiceOverride,
  }) async {
    session.state = SessionState.connected;
    state = state.copyWith();
  }
}

// Pre-populated mock with initial session
class PrePopulatedTerminalSessionNotifier extends TerminalSessionNotifier {
  @override
  TerminalSessionsState build() {
    final session = TerminalSession(id: '1', name: 'Session 1');
    session.state = SessionState.connected;
    return TerminalSessionsState(sessions: [session], activeSessionId: '1');
  }

  @override
  Future<String> createSession({
    String? name,
    String? initialDirectory,
    NativeTerminalService? nativeServiceOverride,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final session = TerminalSession(
      id: id,
      name: name ?? 'Session ${state.sessions.length + 1}',
      initialDirectory: initialDirectory,
    );
    session.state = SessionState.connected;
    state = state.copyWith(
      sessions: [...state.sessions, session],
      activeSessionId: id,
    );
    return id;
  }

  @override
  Future<void> connectSession(
    TerminalSession session, {
    NativeTerminalService? nativeServiceOverride,
  }) async {
    session.state = SessionState.connected;
    state = state.copyWith();
  }
}

// Mock for connecting state
class ConnectingTerminalSessionNotifier extends TerminalSessionNotifier {
  @override
  TerminalSessionsState build() {
    final session = TerminalSession(id: '1', name: 'Session 1');
    session.state = SessionState.connecting;
    return TerminalSessionsState(sessions: [session], activeSessionId: '1');
  }

  @override
  Future<void> connectSession(
    TerminalSession session, {
    NativeTerminalService? nativeServiceOverride,
  }) async {
    session.state = SessionState.connecting;
  }
}

// Mock for failed state
class FailedTerminalSessionNotifier extends TerminalSessionNotifier {
  bool reconnectCalled = false;

  @override
  TerminalSessionsState build() {
    final session = TerminalSession(id: '1', name: 'Session 1');
    session.state = SessionState.failed;
    session.lastError = 'Connection failed';
    return TerminalSessionsState(sessions: [session], activeSessionId: '1');
  }

  @override
  Future<void> reconnectSession(
    TerminalSession session, {
    NativeTerminalService? nativeServiceOverride,
  }) async {
    reconnectCalled = true;
    session.state = SessionState.connected;
    state = state.copyWith();
  }
}

// Mock for multi-session state
class MultiSessionTerminalSessionNotifier extends TerminalSessionNotifier {
  @override
  TerminalSessionsState build() {
    final session1 = TerminalSession(id: '1', name: 'Session 1');
    session1.state = SessionState.connected;
    final session2 = TerminalSession(id: '2', name: 'Session 2');
    session2.state = SessionState.connected;
    return TerminalSessionsState(
      sessions: [session1, session2],
      activeSessionId: '1',
    );
  }
}

void main() {
  group('TerminalWidget UI Tests', () {
    // Note: xterm has a blinking cursor animation that never settles.
    // Use tester.pump(duration) instead of pumpAndSettle() for these tests.

    testWidgets('shows add session button when session exists', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider
                .overrideWith(PrePopulatedTerminalSessionNotifier.new),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      // Use pump with duration instead of pumpAndSettle
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      // Should show add button
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('tapping add creates new session', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider
                .overrideWith(PrePopulatedTerminalSessionNotifier.new),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TerminalWidget)),
      );

      // Initial: 1 pre-populated session
      expect(container.read(terminalSessionsProvider).sessions.length, 1);

      // Tap add button
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump(const Duration(milliseconds: 100));

      // Should have 2 sessions now
      expect(container.read(terminalSessionsProvider).sessions.length, 2);
    });

    testWidgets('shows session name in tab', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider
                .overrideWith(PrePopulatedTerminalSessionNotifier.new),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      // Should show session name
      expect(find.text('Session 1'), findsOneWidget);
    });

    testWidgets('shows terminal icon', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider
                .overrideWith(PrePopulatedTerminalSessionNotifier.new),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      // Should show terminal icon
      expect(find.byIcon(Icons.terminal), findsOneWidget);
    });

    testWidgets('shows termux missing UI when not installed', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => false),
            terminalSessionsProvider
                .overrideWith(MockTerminalSessionNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      // Should show Termux not installed message
      expect(find.textContaining('Termux'), findsAtLeastNWidgets(1));
    });

    testWidgets('renders progress indicator when session state is connecting',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider
                .overrideWith(ConnectingTerminalSessionNotifier.new),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      // Should render CircularProgressIndicator in tab and view overlay
      expect(
        find.byType(CircularProgressIndicator),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets(
        'renders error icon and Retry Connection button when session state is failed',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider
                .overrideWith(FailedTerminalSessionNotifier.new),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      // Should show error icon in tab
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      // Should show Retry Connection button in view overlay
      expect(find.text('Retry Connection'), findsOneWidget);
    });

    testWidgets('tapping Retry Connection button invokes reconnectSession',
        (tester) async {
      final failedNotifier = FailedTerminalSessionNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider.overrideWith(() => failedNotifier),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(failedNotifier.reconnectCalled, isFalse);

      await tester.tap(find.text('Retry Connection'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(failedNotifier.reconnectCalled, isTrue);
    });

    testWidgets('tapping tab container switches active session',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider
                .overrideWith(MultiSessionTerminalSessionNotifier.new),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TerminalWidget)),
      );

      // Initially active session is Session 1
      expect(
        container.read(terminalSessionsProvider).activeSessionId,
        '1',
      );

      // Tap on Session 2 tab
      await tester.tap(find.text('Session 2'));
      await tester.pump(const Duration(milliseconds: 100));

      // Active session should be updated to Session 2
      expect(
        container.read(terminalSessionsProvider).activeSessionId,
        '2',
      );
    });

    testWidgets(
        'tapping close icon closes active session when multiple sessions exist',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            termuxInstalledProvider.overrideWith((ref) async => true),
            terminalSessionsProvider
                .overrideWith(MultiSessionTerminalSessionNotifier.new),
            terminalCommandProvider.overrideWith(TerminalCommandNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(body: TerminalWidget()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TerminalWidget)),
      );

      // Initially 2 sessions exist
      expect(container.read(terminalSessionsProvider).sessions.length, 2);

      // Close icon is visible on active session (Session 1)
      expect(find.byIcon(Icons.close), findsOneWidget);

      // Tap close icon
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump(const Duration(milliseconds: 100));

      // Sessions count should drop to 1, and active session should now be Session 2
      expect(container.read(terminalSessionsProvider).sessions.length, 1);
      expect(
        container.read(terminalSessionsProvider).activeSessionId,
        '2',
      );
    });
  });
}
