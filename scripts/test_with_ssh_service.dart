#!/usr/bin/env dart
// Test the connection with the real SSHService
// Run with: dart run scripts/test_with_ssh_service.dart

import 'dart:io';
import 'package:termux_flutter_ide/termux/ssh_service.dart';
import 'package:termux_flutter_ide/termux/termux_bridge.dart';

void main() async {
  print('\n🔐 Testing the Termux connection with SSHService\n');
  print('=' * 60);

  // Note: this requires ADB port forwarding first:
  // adb -s RFCNC0WNT9H forward tcp:8022 tcp:8022

  final bridge = TermuxBridge();
  final ssh = SSHService(bridge);

  try {
    _log('🔌 Preparing connection...');
    _log('  Host: 127.0.0.1:8022');
    _log('  User: (auto-detected)');
    _log('  Password: termux');

    _log('\n🔄 Connecting...');
    await ssh.connect();

    if (ssh.isConnected) {
      _log('✅ SSH connected!');

      // Test command execution
      _log('\n📋 Testing command execution:');

      final whoamiResult = await ssh.executeWithDetails('whoami');
      _log('  whoami: ${whoamiResult.stdout.trim()}');

      final pwdResult = await ssh.executeWithDetails('pwd');
      _log('  pwd: ${pwdResult.stdout.trim()}');

      final homeResult = await ssh.executeWithDetails('echo \$HOME');
      _log('  HOME: ${homeResult.stdout.trim()}');

      _log('\n🎉 All tests passed!');
    } else {
      _log('❌ Connection failed');
    }
  } catch (e, stack) {
    _log('❌ Error: $e');
    _log('Stack trace:');
    print(stack);
  } finally {
    await ssh.disconnect();
    _log('\n👋 Disconnected');
  }

  exit(0);
}

void _log(String message) {
  final timestamp = DateTime.now().toIso8601String().substring(11, 19);
  print('[$timestamp] $message');
}
