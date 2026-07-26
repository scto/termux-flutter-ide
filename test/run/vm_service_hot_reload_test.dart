import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/run/flutter_runner_service.dart';
import 'package:termux_flutter_ide/run/vm_service_manager.dart';
import 'package:termux_flutter_ide/terminal/terminal_session.dart';
import 'package:termux_flutter_ide/terminal/native_terminal_service.dart';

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
    return 'fake_vm_session_1';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VM Service Hot Reload & Restart Tests', () {
    late ProviderContainer container;
    late FakeNativeTerminalService fakeNativeService;

    setUp(() {
      fakeNativeService = FakeNativeTerminalService();
      container = ProviderContainer(
        overrides: [
          nativeTerminalServiceProvider.overrideWithValue(fakeNativeService),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('reloadSources returns false when disconnected', () async {
      final manager = container.read(vmServiceManagerProvider);
      expect(manager.status, equals(VMServiceStatus.disconnected));

      final result = await manager.reloadSources();
      expect(result, isFalse);
    });

    test('hotRestart returns false when disconnected', () async {
      final manager = container.read(vmServiceManagerProvider);
      final result = await manager.hotRestart();
      expect(result, isFalse);
    });

    test('FlutterRunnerService hotReload sends r to active session when running', () async {
      final runner = container.read(flutterRunnerServiceProvider);
      final sessionsNotifier = container.read(terminalSessionsProvider.notifier);

      final session = TerminalSession(id: 'run_session_1', name: 'Run');
      sessionsNotifier.addSession(session);

      await sessionsNotifier.connectSession(session, nativeServiceOverride: fakeNativeService);

      container.read(activeRunnerSessionIdProvider.notifier).set('run_session_1');
      container.read(runnerStateProvider.notifier).setState(RunnerState.running);

      await runner.hotReload();

      expect(fakeNativeService.writtenData, contains('r'));
    });

    test('FlutterRunnerService hotRestart sends R to active session when running', () async {
      final runner = container.read(flutterRunnerServiceProvider);
      final sessionsNotifier = container.read(terminalSessionsProvider.notifier);

      final session = TerminalSession(id: 'run_session_2', name: 'Run');
      sessionsNotifier.addSession(session);

      await sessionsNotifier.connectSession(session, nativeServiceOverride: fakeNativeService);

      container.read(activeRunnerSessionIdProvider.notifier).set('run_session_2');
      container.read(runnerStateProvider.notifier).setState(RunnerState.running);

      await runner.hotRestart();

      expect(fakeNativeService.writtenData, contains('R'));
    });
  });
}
