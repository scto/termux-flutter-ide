#!/usr/bin/env dart
// Pure Dart SSH test - no Flutter dependency
// Run with: dart run scripts/test_ssh_pure.dart

import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:dartssh2/dartssh2.dart';

void main() async {
  print('\n🔐 Pure Dart SSH connection test\n');
  print('=' * 60);

  // Make sure ADB port forwarding is set up:
  // adb -s RFCNC0WNT9H forward tcp:8022 tcp:8022

  SSHClient? client;

  try {
    _log('🔌 Connecting to 127.0.0.1:8022...');

    final socket = await SSHSocket.connect('127.0.0.1', 8022);

    _log('✅ Socket connected');

    _log('🔐 SSH client handshake...');

    client = SSHClient(
      socket,
      username: 'u0_a1258', // Calculated from UID 11258
      keepAliveInterval: const Duration(seconds: 10),
      onPasswordRequest: () {
        _log('  📝 Password requested');
        return 'termux';
      },
      onUserInfoRequest: (request) {
        _log('  📝 Keyboard-interactive auth (${request.prompts.length} prompts)');
        return request.prompts.map((_) => 'termux').toList();
      },
    );

    _log('⏳ Waiting for authentication...');
    await client.authenticated.timeout(
      const Duration(seconds: 15),
      onTimeout: () => throw TimeoutException('Authentication timeout'),
    );

    _log('✅ SSH authentication succeeded!');

    // Test command execution
    _log('\n📋 Testing command execution:');

    final whoamiResult = await client.run('whoami');
    _log('  whoami: ${utf8.decode(whoamiResult).trim()}');

    final pwdResult = await client.run('pwd');
    _log('  pwd: ${utf8.decode(pwdResult).trim()}');

    final homeResult = await client.run('echo \$HOME');
    _log('  HOME: ${utf8.decode(homeResult).trim()}');

    final lsResult = await client.run('ls -la');
    _log('  ls -la (first 10 lines):');
    final lsLines = utf8.decode(lsResult).split('\n');
    for (var i = 0; i < lsLines.length && i < 10; i++) {
      _log('    ${lsLines[i]}');
    }

    _log('\n🎉 SSH test succeeded! All commands ran fine');
  } catch (e, stack) {
    _log('❌ Error: $e');
    _log('\nStack trace:');
    print(stack);

    _log('\n💡 Possible problems:');
    _log('  1. ADB port forwarding is not set up');
    _log('     Run: adb -s RFCNC0WNT9H forward tcp:8022 tcp:8022');
    _log('  2. sshd is not running in Termux');
    _log('  3. Wrong password (default: termux)');
    _log('  4. Wrong username (currently: u0_a1258)');
  } finally {
    if (client != null) {
      client.close();
      _log('\n👋 SSH connection closed');
    }
  }

  exit(0);
}

void _log(String message) {
  final timestamp = DateTime.now().toIso8601String().substring(11, 19);
  print('[$timestamp] $message');
}
