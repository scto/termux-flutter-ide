import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/run/flutter_runner_service.dart';
import 'package:termux_flutter_ide/terminal/terminal_session.dart';
import 'package:termux_flutter_ide/terminal/native_terminal_service.dart';
import 'package:termux_flutter_ide/core/providers.dart';

class FakeNativeTerminalService extends NativeTerminalService {
  final _outputController = StreamController<TerminalOutputEvent>.broadcast();
  final _finishedController = StreamController<TerminalFinishedEvent>.broadcast();
  final List<String> writtenData = [];

  @override
  Stream<TerminalOutputEvent> get onOutput => _outputController.stream;

  @override
  Stream<TerminalFinishedEvent> get onSessionFinished => _finishedController.stream;

  void emitOutput(String sessionId, String text) {
    _outputController.add(TerminalOutputEvent(sessionId, text));
  }

  @override
  Future<String> createSession({String? cwd, String? shellPath}) async {
    return 'fake_build_apk_session';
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

  group('Flutter Build APK Orchestration Tests', () {
    late ProviderContainer container;
    late FakeNativeTerminalService fakeNativeService;

    setUp(() {
      fakeNativeService = FakeNativeTerminalService();
      container = ProviderContainer(
        overrides: [
          nativeTerminalServiceProvider.overrideWithValue(fakeNativeService),
          projectPathProvider.overrideWith(() => TestProjectPathNotifier('/data/data/com.termux/files/home/my_app')),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('buildApk fails gracefully when projectPath is null', () async {
      final nullContainer = ProviderContainer(
        overrides: [
          nativeTerminalServiceProvider.overrideWithValue(fakeNativeService),
          projectPathProvider.overrideWith(() => TestProjectPathNotifier(null)),
        ],
      );

      final runner = nullContainer.read(flutterRunnerServiceProvider);
      final result = await runner.buildApk();

      expect(result, isNull);
      expect(nullContainer.read(runnerStateProvider), equals(RunnerState.error));
      expect(nullContainer.read(runnerErrorProvider), contains('Please open a Flutter project first'));

      nullContainer.dispose();
    });

    test('buildApk constructs correct command and parses output path', () async {
      final runner = container.read(flutterRunnerServiceProvider);

      final buildFuture = runner.buildApk(release: true);

      // Give event loop time to process session connection and write command
      await Future.delayed(const Duration(milliseconds: 50));

      expect(container.read(runnerStateProvider), equals(RunnerState.running));

      // Emit simulated build progress and success from PTY
      fakeNativeService.emitOutput(
        'fake_build_apk_session',
        'Running Gradle task \'assembleRelease\'...\n'
        'Built build/app/outputs/flutter-apk/app-release.apk (14.2 MB).\n'
        'BUILD SUCCESSFUL in 45s\n',
      );

      final apkPath = await buildFuture;

      expect(apkPath, equals('build/app/outputs/flutter-apk/app-release.apk'));
      expect(container.read(runnerStateProvider), equals(RunnerState.stopped));
      expect(fakeNativeService.writtenData.join(), contains('flutter build apk --release'));
    });

    test('buildApk debug mode uses --debug flag', () async {
      final runner = container.read(flutterRunnerServiceProvider);

      final buildFuture = runner.buildApk(release: false);
      await Future.delayed(const Duration(milliseconds: 50));

      fakeNativeService.emitOutput(
        'fake_build_apk_session',
        'Built build/app/outputs/flutter-apk/app-debug.apk (18.1 MB).\n',
      );

      final apkPath = await buildFuture;
      expect(apkPath, equals('build/app/outputs/flutter-apk/app-debug.apk'));
      expect(fakeNativeService.writtenData.join(), contains('flutter build apk --debug'));
    });
  });
}
