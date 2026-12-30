import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../termux/termux_bridge.dart';
import '../termux/termux_providers.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// Termux interaction test page
///
/// This page tests every Termux Bridge feature individually
/// to confirm that all interactions work.
///
/// Usage: navigate to this page in the app to start testing.
class TermuxDebugPage extends ConsumerStatefulWidget {
  const TermuxDebugPage({super.key});

  @override
  ConsumerState<TermuxDebugPage> createState() => _TermuxDebugPageState();
}

class _TermuxDebugPageState extends ConsumerState<TermuxDebugPage> {
  final List<_TestResult> _results = [];
  bool _isRunning = false;
  String _customCommand = '';
  String _customOutput = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        title: Text(l10n.termuxDebug),
        backgroundColor: const Color(0xFF181825),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow),
            onPressed: _isRunning ? null : _runAllTests,
            tooltip: l10n.runAllTests,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => setState(() => _results.clear()),
            tooltip: l10n.clearResults,
          ),
        ],
      ),
      body: Column(
        children: [
          // Custom command input
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF181825),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    style: const TextStyle(
                        color: Colors.white, fontFamily: 'monospace'),
                    decoration: InputDecoration(
                      hintText: l10n.enterCustomCommand,
                      hintStyle: TextStyle(color: Colors.grey),
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onChanged: (v) => _customCommand = v,
                    onSubmitted: (_) => _runCustomCommand(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _runCustomCommand,
                  child: Text(l10n.run),
                ),
              ],
            ),
          ),
          // Custom command output
          if (_customOutput.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: const Color(0xFF11111B),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.output2, style: TextStyle(color: Colors.amber)),
                  const SizedBox(height: 4),
                  SelectableText(
                    _customOutput,
                    style: const TextStyle(
                        color: Colors.white70,
                        fontFamily: 'monospace',
                        fontSize: 12),
                  ),
                ],
              ),
            ),
          const Divider(height: 1, color: Colors.grey),
          // Test result list
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Text(
                      l10n.tapInTheTopRightTo,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (context, index) =>
                        _buildResultTile(_results[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultTile(_TestResult result) {
    final icon = result.status == _TestStatus.pass
        ? const Icon(Icons.check_circle, color: Colors.green)
        : result.status == _TestStatus.fail
            ? const Icon(Icons.error, color: Colors.red)
            : result.status == _TestStatus.warning
                ? const Icon(Icons.warning, color: Colors.orange)
                : const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2));

    return ExpansionTile(
      leading: icon,
      title: Text(result.name, style: const TextStyle(color: Colors.white)),
      subtitle: Text(result.summary,
          style: const TextStyle(color: Colors.grey, fontSize: 12)),
      children: [
        if (result.details.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: const Color(0xFF11111B),
            child: SelectableText(
              result.details,
              style: const TextStyle(
                  color: Colors.white70, fontFamily: 'monospace', fontSize: 12),
            ),
          ),
      ],
    );
  }

  Future<void> _runCustomCommand() async {
    if (_customCommand.isEmpty) return;

    final bridge = ref.read(termuxBridgeProvider);
    setState(() => _customOutput = l10n.running);

    final result =
        await bridge.executeCommand(_customCommand, background: true);

    setState(() {
      _customOutput = '''exitCode: ${result.exitCode}
success: ${result.success}
stdout:
${result.stdout}
stderr:
${result.stderr}''';
    });
  }

  Future<void> _runAllTests() async {
    setState(() {
      _isRunning = true;
      _results.clear();
    });

    final bridge = ref.read(termuxBridgeProvider);

    // Test 1: isTermuxInstalled
    await _runTest(l10n.n1TermuxInstallationCheck, () async {
      final installed = await bridge.isTermuxInstalled();
      return _TestResult(
        name: l10n.n1TermuxInstallationCheck,
        status: installed ? _TestStatus.pass : _TestStatus.fail,
        summary: installed ? l10n.installed2 : l10n.notInstalled,
        details: 'isTermuxInstalled() = $installed',
      );
    });

    // Test 2: checkExternalAppsAllowed
    await _runTest('2. allow-external-apps', () async {
      final status = await bridge.checkExternalAppsAllowed();
      return _TestResult(
        name: '2. allow-external-apps',
        status: status == ExternalAppsStatus.allowed
            ? _TestStatus.pass
            : _TestStatus.fail,
        summary:
            status == ExternalAppsStatus.allowed ? l10n.enabled : l10n.notEnabled(status),
        details: 'checkExternalAppsAllowed() = $status',
      );
    });

    // Test 3: canDrawOverlays
    await _runTest(l10n.n3OverlayPermission, () async {
      final canOverlay = await bridge.canDrawOverlays();
      return _TestResult(
        name: l10n.n3OverlayPermission,
        status: canOverlay ? _TestStatus.pass : _TestStatus.warning,
        summary: canOverlay ? l10n.granted : l10n.notGranted,
        details: 'canDrawOverlays() = $canOverlay',
      );
    });

    // Test 4: checkTermuxPrefix
    await _runTest(l10n.n4TermuxEnvironmentVariables, () async {
      final prefixOk = await bridge.checkTermuxPrefix();
      return _TestResult(
        name: l10n.n4TermuxEnvironmentVariables,
        status: prefixOk ? _TestStatus.pass : _TestStatus.fail,
        summary: prefixOk ? l10n.ok : l10n.problem,
        details: 'checkTermuxPrefix() = $prefixOk',
      );
    });

    // Test 5: checkSSHServiceStatus
    await _runTest(l10n.n5SshServiceStatus, () async {
      final sshOk = await bridge.checkSSHServiceStatus();
      return _TestResult(
        name: l10n.n5SshServiceStatus,
        status: sshOk ? _TestStatus.pass : _TestStatus.warning,
        summary: sshOk ? l10n.running2 : l10n.notStarted,
        details: 'checkSSHServiceStatus() = $sshOk',
      );
    });

    // Test 6: executeCommand (echo)
    await _runTest(l10n.n6BasicCommandEcho, () async {
      final result =
          await bridge.executeCommand('echo "Hello Termux"', background: true);
      return _TestResult(
        name: l10n.n6BasicCommandEcho,
        status: result.success && result.stdout.contains('Hello Termux')
            ? _TestStatus.pass
            : _TestStatus.fail,
        summary: result.success ? l10n.success2 : l10n.failedExit(result.exitCode),
        details: 'stdout: ${result.stdout}\nstderr: ${result.stderr}',
      );
    });

    // Test 7: executeCommand (ls)
    await _runTest(l10n.n7FileSystemLs, () async {
      final result = await bridge.executeCommand(
          'ls -la /data/data/com.termux/files/home',
          background: true);
      return _TestResult(
        name: l10n.n7FileSystemLs,
        status: result.success ? _TestStatus.pass : _TestStatus.fail,
        summary: result.success ? l10n.success2 : l10n.failed2,
        details: result.stdout,
      );
    });

    // Test 8: executeCommand (which)
    await _runTest(l10n.n8PathCheck, () async {
      final result =
          await bridge.executeCommand('echo \$PATH', background: true);
      final hasPath = result.stdout.contains('/data/data/com.termux');
      return _TestResult(
        name: l10n.n8PathCheck,
        status: hasPath ? _TestStatus.pass : _TestStatus.warning,
        summary: hasPath ? l10n.correct : l10n.possiblyWrong,
        details: 'PATH = ${result.stdout}',
      );
    });

    // Test 9: isFlutterInstalled
    await _runTest(l10n.n9FlutterInstallation, () async {
      final flutterOk = await bridge.isFlutterInstalled();
      return _TestResult(
        name: l10n.n9FlutterInstallation,
        status: flutterOk ? _TestStatus.pass : _TestStatus.warning,
        summary: flutterOk ? l10n.installed2 : l10n.notInstalled2,
        details: 'isFlutterInstalled() = $flutterOk',
      );
    });

    setState(() => _isRunning = false);
  }

  Future<void> _runTest(
      String name, Future<_TestResult> Function() test) async {
    // Add loading state
    setState(() {
      _results.add(_TestResult(
        name: name,
        status: _TestStatus.running,
        summary: l10n.running,
        details: '',
      ));
    });

    try {
      final result = await test();
      setState(() {
        _results[_results.length - 1] = result;
      });
    } catch (e) {
      setState(() {
        _results[_results.length - 1] = _TestResult(
          name: name,
          status: _TestStatus.fail,
          summary: l10n.exception,
          details: e.toString(),
        );
      });
    }
  }
}

enum _TestStatus { running, pass, fail, warning }

class _TestResult {
  final String name;
  final _TestStatus status;
  final String summary;
  final String details;

  const _TestResult({
    required this.name,
    required this.status,
    required this.summary,
    required this.details,
  });
}
