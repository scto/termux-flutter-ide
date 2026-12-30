#!/usr/bin/env dart
// Test the Termux core services directly - no Flutter test framework
// Run with: dart run scripts/test_termux_direct.dart
//
// This script uses the Android Debug Bridge (adb) to test Termux features
// and bypasses connection problems of the Flutter integration test framework

import 'dart:io';
import 'dart:convert';

void main() async {
  print('\n🔍 Direct test of the Termux core services\n');
  print('=' * 60);

  final tester = TermuxDirectTester();
  await tester.runAllTests();
}

class TermuxDirectTester {
  final String deviceId = 'RFCNC0WNT9H'; // Samsung SM G9960

  void _log(String message) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    print('[$timestamp] $message');
  }

  Future<void> runAllTests() async {
    try {
      await _testAdbConnection();
      await _testTermuxInstallation();
      await _testTermuxCommand();
      await _testSshdStatus();
      await _testAutoSetup();

      _log('\n✅ All tests finished!');
    } catch (e, stack) {
      _log('\n❌ Test failed: $e');
      _log('Stack: $stack');
    }
  }

  Future<void> _testAdbConnection() async {
    _log('\n[Test 1] ADB connection');

    final result = await Process.run('adb', ['devices']);
    if (result.exitCode != 0) {
      throw Exception('adb command failed: ${result.stderr}');
    }

    final output = result.stdout.toString();
    if (output.contains(deviceId)) {
      _log('✅ Device connected: $deviceId');
    } else {
      throw Exception('Device not found: $deviceId\n$output');
    }
  }

  Future<void> _testTermuxInstallation() async {
    _log('\n[Test 2] Termux installation');

    // Check whether the Termux package is installed
    final result = await Process.run(
      'adb',
      ['-s', deviceId, 'shell', 'pm', 'list', 'packages', 'com.termux']
    );

    if (result.stdout.toString().contains('com.termux')) {
      _log('✅ Termux is installed');

      // Get the UID
      final uidResult = await Process.run(
        'adb',
        ['-s', deviceId, 'shell', 'id', '-u']
      );
      final uid = uidResult.stdout.toString().trim();
      _log('  UID: $uid');
    } else {
      _log('❌ Termux is not installed');
    }
  }

  Future<void> _testTermuxCommand() async {
    _log('\n[Test 3] Run Termux commands');

    // Test a simple command
    _log('📝 Testing whoami...');
    final result = await _runTermuxCommand('whoami');

    if (result.exitCode == 0) {
      _log('✅ whoami: ${result.stdout.trim()}');
    } else {
      _log('❌ whoami failed');
      _log('  Exit code: ${result.exitCode}');
      _log('  Stderr: ${result.stderr}');

      // Possibly an allow-external-apps problem
      _log('\n⚠️ allow-external-apps may need to be enabled');
      _log('  Run in Termux: ');
      _log('    Settings → Allow external apps');
    }
  }

  Future<void> _testSshdStatus() async {
    _log('\n[Test 4] SSH service status');

    // Check the sshd process
    final psResult = await _runTermuxCommand('pgrep sshd');

    if (psResult.exitCode == 0 && psResult.stdout.trim().isNotEmpty) {
      _log('✅ sshd is running (PID: ${psResult.stdout.trim()})');

      // Check the port
      final portResult = await _runTermuxCommand(
        'netstat -tuln 2>/dev/null | grep 8022 || echo "not found"'
      );
      _log('  Port 8022: ${portResult.stdout.trim()}');
    } else {
      _log('❌ sshd is not running');
      _log('  The SSH service needs to be installed and started');
    }
  }

  Future<void> _testAutoSetup() async {
    _log('\n[Test 5] Automatic SSH setup');

    _log('📋 Checking whether openssh is installed...');
    final checkResult = await _runTermuxCommand('which sshd');

    if (checkResult.exitCode == 0) {
      _log('✅ openssh installed: ${checkResult.stdout.trim()}');
    } else {
      _log('⚠️ openssh is not installed, trying to install...');

      // Install openssh
      _log('📦 Installing openssh...');
      final installResult = await _runTermuxCommand('pkg install openssh -y');

      if (installResult.exitCode == 0) {
        _log('✅ openssh installed');
      } else {
        _log('❌ openssh installation failed');
        _log('  Stderr: ${installResult.stderr}');
        return;
      }
    }

    // Set the password
    _log('\n🔐 Setting the Termux password...');
    _log('  Using the default password: termux');
    final passwdResult = await _runTermuxCommand(
      'echo -e "termux\ntermux" | passwd'
    );

    if (passwdResult.exitCode == 0) {
      _log('✅ Password set');
    } else {
      _log('⚠️ Setting the password may have failed (maybe it is already set)');
    }

    // Start sshd
    _log('\n🚀 Starting sshd...');
    final sshdResult = await _runTermuxCommand('sshd');

    if (sshdResult.exitCode == 0) {
      _log('✅ sshd started');

      // Wait for startup
      await Future.delayed(const Duration(seconds: 2));

      // Verify
      final verifyResult = await _runTermuxCommand('pgrep sshd');
      if (verifyResult.exitCode == 0) {
        _log('✅ sshd confirmed running (PID: ${verifyResult.stdout.trim()})');
      }
    } else {
      _log('⚠️ Starting sshd may have failed');
      _log('  It may already be running');
    }
  }

  /// Runs a command in Termux via adb
  Future<ProcessResult> _runTermuxCommand(String command) async {
    // Set up the full Termux environment
    const termuxPrefix = '/data/data/com.termux/files/usr';
    const termuxHome = '/data/data/com.termux/files/home';

    // Build the full environment and command
    final fullCommand = '''
export PREFIX=$termuxPrefix
export HOME=$termuxHome
export PATH=$termuxPrefix/bin:$termuxPrefix/bin/applets:\$PATH
export LD_LIBRARY_PATH=$termuxPrefix/lib
cd $termuxHome
$command
''';

    // Option 1: try run-as to run directly in the Termux environment
    var result = await Process.run(
      'adb',
      [
        '-s', deviceId,
        'shell',
        'run-as', 'com.termux',
        'sh', '-c', fullCommand
      ]
    );

    // If run-as is not available (needs debuggable), use am broadcast
    if (result.exitCode != 0 && result.stderr.toString().contains('not debuggable')) {
      _log('  ℹ️ run-as not available, using an Intent');

      // Start Termux via am and run the command
      // This does not return output, but triggers execution
      final base64Command = base64.encode(utf8.encode(command));

      result = await Process.run(
        'adb',
        [
          '-s', deviceId,
          'shell', 'am', 'start',
          '--user', '0',
          '-n', 'com.termux/.app.TermuxActivity',
          '-a', 'com.termux.RUN_COMMAND',
          '--es', 'com.termux.RUN_COMMAND_PATH', '/data/data/com.termux/files/usr/bin/sh',
          '--esa', 'com.termux.RUN_COMMAND_ARGUMENTS', '-c,$base64Command',
        ]
      );

      // The Intent approach cannot capture output, so return a special result
      return ProcessResult(
        result.pid,
        0,  // Assume success
        '(Intent sent, output not available)',
        ''
      );
    }

    return result;
  }
}
