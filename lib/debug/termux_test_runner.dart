import 'package:flutter/material.dart';
import '../termux/termux_bridge.dart';
import '../termux/ssh_service.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// Standalone Termux test runner - tests all core services on a real device
class TermuxTestRunner extends StatefulWidget {
  const TermuxTestRunner({super.key});

  @override
  State<TermuxTestRunner> createState() => _TermuxTestRunnerState();
}

class _TermuxTestRunnerState extends State<TermuxTestRunner> {
  final _bridge = TermuxBridge();
  late final SSHService _ssh;
  final _logs = <String>[];
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _ssh = SSHService(_bridge);
  }

  @override
  void dispose() {
    _ssh.disconnect();
    super.dispose();
  }

  void _log(String message) {
    setState(() => _logs.add('[${DateTime.now().toIso8601String().substring(11, 19)}] $message'));
    debugPrint(message);
  }

  Future<void> _runAllTests() async {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
      _logs.clear();
    });

    try {
      await _testTermuxBridge();
      await _testAutoSetup();
      await _testSSH();
      await _testCommands();

      _log(l10n.allTestsFinished);
    } catch (e, stack) {
      _log(l10n.testFailed(e));
      _log('Stack: $stack');
    } finally {
      setState(() => _isRunning = false);
    }
  }

  Future<void> _testTermuxBridge() async {
    _log(l10n.test1TermuxbridgeBasics);

    // 1.1 Check installation
    _log(l10n.checkingTermuxInstallation);
    final isInstalled = await _bridge.isTermuxInstalled();
    _log(isInstalled ? l10n.termuxIsInstalled : l10n.termuxIsNotInstalled);

    // 1.2 Get UID
    _log(l10n.gettingUid);
    final uid = await _bridge.getTermuxUid();
    _log('✅ UID: $uid');

    // 1.3 Check permission
    _log(l10n.checkingExternalAppsPermission);
    final status = await _bridge.checkExternalAppsAllowed();
    _log(l10n.status(status));

    if (status != ExternalAppsStatus.allowed) {
      _log(l10n.allowExternalAppsMustBeEnabled);
      _log(l10n.openingTermux);
      await _bridge.openTermux();
      _log(l10n.enableAllowExternalAppsInThe);
      _log(l10n.waiting10Seconds);
      await Future.delayed(const Duration(seconds: 10));
    }

    // 1.4 Test a simple command
    _log(l10n.runningWhoami);
    final whoami = await _bridge.executeCommand('whoami');
    if (whoami.success) {
      _log('✅ whoami: ${whoami.stdout.trim()}');
    } else {
      _log(l10n.whoamiFailedExitcode(whoami.exitCode));
    }
  }

  Future<void> _testAutoSetup() async {
    _log(l10n.test2AutomaticSshSetup);

    _log(l10n.openingTermux);
    await _bridge.openTermux();
    await Future.delayed(const Duration(seconds: 2));

    _log(l10n.runningSetuptermuxssh);
    final result = await _bridge.setupTermuxSSH();

    if (result.success) {
      _log(l10n.sshSetUp);
    } else {
      _log(l10n.automaticSetupFailedTryingManualCommands);

      _log(l10n.installingOpenssh);
      final install = await _bridge.executeCommand('pkg install openssh -y');
      _log(install.success ? l10n.installed : l10n.installationFailed);

      _log(l10n.startingSshd);
      final sshd = await _bridge.executeCommand('sshd');
      _log(sshd.success ? l10n.started : l10n.startFailed);
    }

    _log(l10n.waiting5SecondsForSshdTo);
    await Future.delayed(const Duration(seconds: 5));
  }

  Future<void> _testSSH() async {
    _log(l10n.test3SshConnection);

    _log(l10n.connecting);
    try {
      await _ssh.connect();

      if (_ssh.isConnected) {
        _log(l10n.sshConnected);

        final result = await _ssh.executeWithDetails('whoami');
        _log(l10n.user(result.stdout.trim()));
      } else {
        _log(l10n.sshConnectionFailed);
      }
    } catch (e) {
      _log(l10n.sshError(e));

      // Diagnose
      _log(l10n.diagnosing);
      final check = await _bridge.executeCommand(
        'pgrep sshd && echo "running" || echo "not running"'
      );
      _log('  sshd: ${check.stdout.trim()}');

      // Retry
      _log(l10n.restartingSshdAndRetrying);
      await _bridge.executeCommand('pkill sshd');
      await Future.delayed(const Duration(seconds: 1));
      await _bridge.executeCommand('sshd');
      await Future.delayed(const Duration(seconds: 3));

      await _ssh.connect();
      _log(_ssh.isConnected ? l10n.retrySucceeded : l10n.retryFailed);
    }
  }

  Future<void> _testCommands() async {
    _log(l10n.test4CommandExecution);

    // TermuxBridge test
    _log('1️⃣ TermuxBridge:');
    final echo = await _bridge.executeCommand('echo "Hello Bridge"');
    _log(echo.success ? '  ✅ ${echo.stdout.trim()}' : l10n.failed);

    final pwd = await _bridge.executeCommand('pwd');
    _log(pwd.success ? '  ✅ pwd: ${pwd.stdout.trim()}' : l10n.pwdFailed);

    // SSH test
    if (_ssh.isConnected) {
      _log('2️⃣ SSH:');
      final sshEcho = await _ssh.executeWithDetails('echo "Hello SSH"');
      _log(sshEcho.exitCode == 0 ? '  ✅ ${sshEcho.stdout.trim()}' : l10n.failed);

      final home = await _ssh.executeWithDetails('echo \$HOME');
      _log('  ✅ HOME: ${home.stdout.trim()}');
    }

    // File operation test
    _log(l10n.n3FileOperations);
    final file = '~/test_${DateTime.now().millisecondsSinceEpoch}.txt';
    final content = 'Test ${DateTime.now()}';

    final write = await _bridge.executeCommand('echo "$content" > $file');
    final read = await _bridge.executeCommand('cat $file');
    final clean = await _bridge.executeCommand('rm -f $file');

    _log(write.success && read.stdout.trim() == content && clean.success
        ? l10n.writeReadDeleteSucceeded
        : l10n.fileOperationsFailed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.termuxCoreServiceTests),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _isRunning ? null : _runAllTests,
              icon: Icon(_isRunning ? Icons.hourglass_empty : Icons.play_arrow),
              label: Text(_isRunning ? l10n.testsRunning : l10n.runAllTests),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.deepPurple, width: 2),
              ),
              child: ListView.builder(
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  final log = _logs[index];
                  Color color = Colors.white;
                  if (log.contains('✅')) color = Colors.green;
                  if (log.contains('❌')) color = Colors.red;
                  if (log.contains('⚠️')) color = Colors.orange;
                  if (log.contains('🎉')) color = Colors.yellow;

                  return Text(
                    log,
                    style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 12,
                      color: color,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
