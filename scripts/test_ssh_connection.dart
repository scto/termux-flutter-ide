#!/usr/bin/env dart
// Test the SSH connection to Termux
// Run with: dart run scripts/test_ssh_connection.dart

import 'dart:io';

void main() async {
  print('\n🔐 Testing SSH connection to Termux\n');
  print('=' * 60);

  final tester = SSHConnectionTester();
  await tester.testConnection();
}

class SSHConnectionTester {
  final String host = '127.0.0.1';
  final int port = 8022;
  final String password = 'termux';

  void _log(String message) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    print('[$timestamp] $message');
  }

  Future<void> testConnection() async {
    _log('Testing SSH connection...');
    _log('  Host: $host:$port');
    _log('  Password: $password');

    // Test 1: check whether the port is listening
    await _testPort();

    // Test 2: try an SSH connection
    await _testSSHCommand();
  }

  Future<void> _testPort() async {
    _log('\n[Test 1] Check SSH port');

    try {
      final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 5));
      _log('✅ Port $port is reachable');
      socket.destroy();
    } catch (e) {
      _log('❌ Port $port is not reachable: $e');
    }
  }

  Future<void> _testSSHCommand() async {
    _log('\n[Test 2] SSH command execution');

    try {
      // Run the SSH command with sshpass (if installed)
      var result = await Process.run(
        'sshpass',
        ['-p', password, 'ssh', '-p', port.toString(), '-o', 'StrictHostKeyChecking=no', 'localhost', 'whoami']
      );

      if (result.exitCode == 0) {
        _log('✅ SSH command succeeded');
        _log('  Output: ${result.stdout.toString().trim()}');
      } else {
        _log('⚠️ SSH command failed');
        _log('  Exit code: ${result.exitCode}');
        _log('  Stderr: ${result.stderr}');
      }
    } catch (e) {
      if (e.toString().contains('No such file')) {
        _log('ℹ️ sshpass is not installed, trying another way...');

        // Try ssh directly (password must be typed manually)
        _log('\nPlease test manually:');
        _log('  ssh -p $port localhost');
        _log('  Password: $password');
      } else {
        _log('❌ Test failed: $e');
      }
    }
  }
}
