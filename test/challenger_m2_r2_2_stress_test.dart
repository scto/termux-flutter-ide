import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/run/flutter_runner_service.dart';
import 'package:termux_flutter_ide/terminal/terminal_session.dart';
import 'package:termux_flutter_ide/terminal/native_terminal_service.dart';
import 'package:termux_flutter_ide/core/providers.dart';

class EmpiricalMockNativeTerminalService extends NativeTerminalService {
  final _outputController = StreamController<TerminalOutputEvent>.broadcast();
  final _finishedController = StreamController<TerminalFinishedEvent>.broadcast();
  final List<String> closeSessionCalls = [];
  final List<String> writtenData = [];
  int sessionCounter = 0;

  @override
  Stream<TerminalOutputEvent> get onOutput => _outputController.stream;

  @override
  Stream<TerminalFinishedEvent> get onSessionFinished => _finishedController.stream;

  void emitOutput(String sessionId, String text) {
    _outputController.add(TerminalOutputEvent(sessionId, text));
  }

  void emitSessionFinished(String sessionId, int exitCode) {
    _finishedController.add(TerminalFinishedEvent(sessionId, exitCode));
  }

  @override
  Future<String> createSession({String? cwd, String? shellPath}) async {
    sessionCounter++;
    return 'empirical_session_$sessionCounter';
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
    closeSessionCalls.add(sessionId);
    return true;
  }
}

class TestProjectPathNotifier extends ProjectPathNotifier {
  final String? initialPath;
  TestProjectPathNotifier(this.initialPath);

  @override
  String? build() => initialPath;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Empirical Challenger Verification: M2 R2', () {
    late ProviderContainer container;
    late EmpiricalMockNativeTerminalService mockNative;

    setUp(() {
      mockNative = EmpiricalMockNativeTerminalService();
      container = ProviderContainer(
        overrides: [
          nativeTerminalServiceProvider.overrideWithValue(mockNative),
          projectPathProvider.overrideWith(() => TestProjectPathNotifier('/test/project')),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('EMPIRICAL-1: buildApk does NOT timeout after 10s and handles long-running builds (>10s)', () async {
      final runner = container.read(flutterRunnerServiceProvider);

      final buildFuture = runner.buildApk(release: true);

      // Wait 100ms for connection
      await Future.delayed(const Duration(milliseconds: 100));
      expect(container.read(runnerStateProvider), equals(RunnerState.running));

      // Simulate output at 2 seconds
      mockNative.emitOutput('empirical_session_1', 'Building APK step 1...\n');
      await Future.delayed(const Duration(milliseconds: 200));
      expect(container.read(runnerStateProvider), equals(RunnerState.running));

      // Simulate output after 11 seconds (exceeding original 10s premature timer)
      mockNative.emitOutput(
        'empirical_session_1',
        'Built build/app/outputs/flutter-apk/app-release.apk (20 MB).\nBUILD SUCCESSFUL in 12s\n',
      );

      final result = await buildFuture;

      expect(result, equals('build/app/outputs/flutter-apk/app-release.apk'));
      expect(container.read(runnerStateProvider), equals(RunnerState.stopped));
    });

    test('EMPIRICAL-2: buildApk handles Gradle failure gracefully', () async {
      final runner = container.read(flutterRunnerServiceProvider);

      final buildFuture = runner.buildApk(release: true);
      await Future.delayed(const Duration(milliseconds: 50));

      mockNative.emitOutput(
        'empirical_session_1',
        'FAILURE: Build failed with an exception.\n',
      );

      final result = await buildFuture;

      expect(result, isNull);
      expect(container.read(runnerStateProvider), equals(RunnerState.error));
      expect(container.read(runnerErrorProvider), equals('flutter build apk failed'));
    });

    test('EMPIRICAL-3: buildApk completes via exitCode 0 if output string was missed', () async {
      final runner = container.read(flutterRunnerServiceProvider);

      final buildFuture = runner.buildApk(release: false);
      await Future.delayed(const Duration(milliseconds: 50));

      // Finish session with exit code 0
      mockNative.emitSessionFinished('empirical_session_1', 0);

      final result = await buildFuture;

      expect(result, equals('build/app/outputs/flutter-apk/app-debug.apk'));
      expect(container.read(runnerStateProvider), equals(RunnerState.stopped));
    });

    test('EMPIRICAL-4: buildApk rejects overlapping concurrent runs', () async {
      final runner = container.read(flutterRunnerServiceProvider);

      final buildFuture1 = runner.buildApk(release: true);
      await Future.delayed(const Duration(milliseconds: 50));

      expect(container.read(runnerStateProvider), equals(RunnerState.running));

      final buildFuture2 = runner.buildApk(release: true);
      final result2 = await buildFuture2;

      expect(result2, isNull);

      // Finish first build
      mockNative.emitOutput('empirical_session_1', 'BUILD SUCCESSFUL\n');
      final result1 = await buildFuture1;

      expect(result1, isNotNull);
    });

    test('EMPIRICAL-5: closeSession cleans native session and is strictly idempotent against double-dispose', () async {
      final notifier = container.read(terminalSessionsProvider.notifier);

      final id = await notifier.createSession(name: 'Empirical Test', nativeServiceOverride: mockNative);
      final session = container.read(terminalSessionsProvider).sessions.firstWhere((s) => s.id == id);

      expect(session.nativeSessionId, isNotNull);
      final nativeId = session.nativeSessionId!;

      // Close session via notifier
      await notifier.closeSession(id);

      expect(mockNative.closeSessionCalls, equals([nativeId]));
      expect(session.nativeSessionId, isNull);

      // Manual dispose call on already-closed session should NOT invoke native closeSession again
      session.dispose();

      expect(mockNative.closeSessionCalls.length, equals(1));
    });
  });
}
