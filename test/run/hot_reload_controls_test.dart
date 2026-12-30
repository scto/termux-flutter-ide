import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/run/hot_reload_controls.dart';
import 'package:termux_flutter_ide/run/flutter_runner_service.dart';
import 'package:termux_flutter_ide/terminal/terminal_session.dart';
import 'package:termux_flutter_ide/run/launch_config.dart';

class MockFlutterRunnerService implements FlutterRunnerService {
  bool hotReloadCalled = false;
  bool hotRestartCalled = false;
  bool stopCalled = false;

  @override
  Future<void> hotReload() async {
    hotReloadCalled = true;
  }

  @override
  Future<void> hotRestart() async {
    hotRestartCalled = true;
  }

  @override
  void stop() {
    stopCalled = true;
  }

  @override
  TerminalSession? get currentSession => null;

  @override
  Future<String?> buildApk({
    bool release = true,
    String? target,
    Map<String, String>? env,
    String? cwd,
  }) async =>
      null;

  @override
  Future<bool> isValidFlutterProject() async => true;

  @override
  Future<void> run(LaunchConfiguration config) async {}
}

void main() {
  group('HotReloadControls Widget Tests', () {
    late MockFlutterRunnerService mockRunnerService;

    setUp(() {
      mockRunnerService = MockFlutterRunnerService();
    });

    testWidgets('HotReloadControls hidden when RunnerState is not running',
        (tester) async {
      final states = [
        RunnerState.idle,
        RunnerState.connecting,
        RunnerState.stopped,
        RunnerState.error,
      ];

      for (final state in states) {
        final container = ProviderContainer(
          overrides: [
            runnerStateProvider.overrideWith(RunnerStateNotifier.new),
            flutterRunnerServiceProvider
                .overrideWithValue(mockRunnerService),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(
                body: Stack(
                  children: [
                    HotReloadControls(),
                  ],
                ),
              ),
            ),
          ),
        );

        container.read(runnerStateProvider.notifier).setState(state);
        await tester.pump();

        expect(find.text('Hot Reload'), findsNothing);
        expect(find.text('Restart'), findsNothing);
        expect(find.text('Stop'), findsNothing);
      }
    });

    testWidgets('HotReloadControls visible when RunnerState is running',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          runnerStateProvider.overrideWith(RunnerStateNotifier.new),
          flutterRunnerServiceProvider.overrideWithValue(mockRunnerService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  HotReloadControls(),
                ],
              ),
            ),
          ),
        ),
      );

      container
          .read(runnerStateProvider.notifier)
          .setState(RunnerState.running);
      await tester.pump();

      expect(find.text('Hot Reload'), findsOneWidget);
      expect(find.text('Restart'), findsOneWidget);
      expect(find.text('Stop'), findsOneWidget);
    });

    testWidgets('Hot Reload button tap triggers runnerService.hotReload()',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          runnerStateProvider.overrideWith(RunnerStateNotifier.new),
          flutterRunnerServiceProvider.overrideWithValue(mockRunnerService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  HotReloadControls(),
                ],
              ),
            ),
          ),
        ),
      );

      container
          .read(runnerStateProvider.notifier)
          .setState(RunnerState.running);
      await tester.pump();

      await tester.tap(find.text('Hot Reload'));
      await tester.pump();

      expect(mockRunnerService.hotReloadCalled, isTrue);
    });

    testWidgets('Hot Restart button tap triggers runnerService.hotRestart()',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          runnerStateProvider.overrideWith(RunnerStateNotifier.new),
          flutterRunnerServiceProvider.overrideWithValue(mockRunnerService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  HotReloadControls(),
                ],
              ),
            ),
          ),
        ),
      );

      container
          .read(runnerStateProvider.notifier)
          .setState(RunnerState.running);
      await tester.pump();

      await tester.tap(find.text('Restart'));
      await tester.pump();

      expect(mockRunnerService.hotRestartCalled, isTrue);
    });

    testWidgets('Stop button tap triggers runnerService.stop()',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          runnerStateProvider.overrideWith(RunnerStateNotifier.new),
          flutterRunnerServiceProvider.overrideWithValue(mockRunnerService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  HotReloadControls(),
                ],
              ),
            ),
          ),
        ),
      );

      container
          .read(runnerStateProvider.notifier)
          .setState(RunnerState.running);
      await tester.pump();

      expect(mockRunnerService.stopCalled, isFalse);

      await tester.tap(find.text('Stop'));
      await tester.pump();

      expect(mockRunnerService.stopCalled, isTrue);
    });
  });

  group('InlineHotReloadControls Widget Tests', () {
    late MockFlutterRunnerService mockRunnerService;

    setUp(() {
      mockRunnerService = MockFlutterRunnerService();
    });

    testWidgets('hidden when RunnerState is not running', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            runnerStateProvider.overrideWith(RunnerStateNotifier.new),
            flutterRunnerServiceProvider.overrideWithValue(mockRunnerService),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: InlineHotReloadControls(),
            ),
          ),
        ),
      );

      expect(find.byTooltip('Hot Reload (r)'), findsNothing);
      expect(find.byTooltip('Hot Restart (R)'), findsNothing);
      expect(find.byTooltip('Stop (q)'), findsNothing);
    });

    testWidgets('visible and triggers actions when RunnerState is running',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          runnerStateProvider.overrideWith(RunnerStateNotifier.new),
          flutterRunnerServiceProvider.overrideWithValue(mockRunnerService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: InlineHotReloadControls(),
            ),
          ),
        ),
      );

      container
          .read(runnerStateProvider.notifier)
          .setState(RunnerState.running);
      await tester.pump();

      expect(find.byTooltip('Hot Reload (r)'), findsOneWidget);
      expect(find.byTooltip('Hot Restart (R)'), findsOneWidget);
      expect(find.byTooltip('Stop (q)'), findsOneWidget);

      await tester.tap(find.byTooltip('Hot Reload (r)'));
      await tester.pump();
      expect(mockRunnerService.hotReloadCalled, isTrue);

      await tester.tap(find.byTooltip('Hot Restart (R)'));
      await tester.pump();
      expect(mockRunnerService.hotRestartCalled, isTrue);

      await tester.tap(find.byTooltip('Stop (q)'));
      await tester.pump();
      expect(mockRunnerService.stopCalled, isTrue);
    });
  });

  group('RunStateIndicator Widget Tests', () {
    testWidgets('hidden when RunnerState is idle', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            runnerStateProvider.overrideWith(RunnerStateNotifier.new),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: RunStateIndicator(),
            ),
          ),
        ),
      );

      expect(find.text('Running'), findsNothing);
      expect(find.text('Connecting...'), findsNothing);
      expect(find.text('Stopped'), findsNothing);
      expect(find.text('Error'), findsNothing);
    });

    testWidgets(
        'renders state text chips correctly for each RunnerState',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          runnerStateProvider.overrideWith(RunnerStateNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: RunStateIndicator(),
            ),
          ),
        ),
      );

      final notifier = container.read(runnerStateProvider.notifier);

      // Connecting state
      notifier.setState(RunnerState.connecting);
      await tester.pump();
      expect(find.text('Connecting...'), findsOneWidget);
      expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);

      // Running state
      notifier.setState(RunnerState.running);
      await tester.pump();
      expect(find.text('Running'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);

      // Stopped state
      notifier.setState(RunnerState.stopped);
      await tester.pump();
      expect(find.text('Stopped'), findsOneWidget);
      expect(find.byIcon(Icons.stop_circle), findsOneWidget);

      // Error state
      notifier.setState(RunnerState.error);
      await tester.pump();
      expect(find.text('Error'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
    });
  });
}
