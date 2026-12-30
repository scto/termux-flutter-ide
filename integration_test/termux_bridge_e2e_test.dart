/// Termux Bridge E2E Test Suite
///
/// This test must run on a real Android device with Termux installed!
/// Run with: flutter test integration_test/termux_bridge_e2e_test.dart -d <device_id>
///
/// Prerequisites:
/// 1. Termux is installed and has been started at least once
/// 2. allow-external-apps=true is set
/// 3. openssh is installed and sshd is running
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:termux_flutter_ide/termux/termux_bridge.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late TermuxBridge bridge;

  setUp(() {
    bridge = TermuxBridge();
  });

  group('🔌 Termux Bridge E2E Tests', () {
    testWidgets('1. isTermuxInstalled - check whether Termux is installed', (tester) async {
      final installed = await bridge.isTermuxInstalled();

      print('📱 Termux installation: ${installed ? "✅ installed" : "❌ not installed"}');
      expect(installed, isTrue, reason: 'Termux must be installed to continue');
    });

    testWidgets('2. checkExternalAppsAllowed - check the external apps permission', (tester) async {
      final status = await bridge.checkExternalAppsAllowed();

      print('🔐 allow-external-apps status: $status');
      expect(status, equals(ExternalAppsStatus.allowed),
          reason: 'allow-external-apps=true must be set');
    });

    testWidgets('3. canDrawOverlays - check the overlay permission', (tester) async {
      final canOverlay = await bridge.canDrawOverlays();

      print('🪟 Overlay permission: ${canOverlay ? "✅ granted" : "⚠️ not granted (optional)"}');
      // This is optional, only a warning
    });

    testWidgets('4. checkTermuxPrefix - check environment variables', (tester) async {
      final prefixOk = await bridge.checkTermuxPrefix();

      print('📂 Termux prefix: ${prefixOk ? "✅ OK" : "❌ broken"}');
      expect(prefixOk, isTrue, reason: 'The Termux environment must be set up correctly');
    });

    testWidgets('5. checkSSHServiceStatus - check the SSH service', (tester) async {
      final sshOk = await bridge.checkSSHServiceStatus();

      print('🔒 SSH service: ${sshOk ? "✅ running" : "⚠️ not started"}');
      // SSH is optional, but recommended
    });

    testWidgets('6. executeCommand - basic command (echo)', (tester) async {
      final result = await bridge.executeCommand('echo "Hello from Termux"',
          background: true);

      print('📤 Command result:');
      print('   exitCode: ${result.exitCode}');
      print('   stdout: ${result.stdout.trim()}');
      print('   stderr: ${result.stderr}');

      expect(result.success, isTrue, reason: 'A basic echo command should succeed');
      expect(result.stdout.trim(), equals('Hello from Termux'));
    });

    testWidgets('7. executeCommand - file system operation (ls)', (tester) async {
      final result = await bridge.executeCommand(
          'ls -la /data/data/com.termux/files/home',
          background: true);

      print('📁 Home directory contents:');
      print(result.stdout);

      expect(result.success, isTrue, reason: 'The ls command should succeed');
    });

    testWidgets('8. executeCommand - environment variable check', (tester) async {
      final result =
          await bridge.executeCommand('echo \$PATH', background: true);

      print('🔧 PATH environment variable:');
      print(result.stdout);

      expect(result.success, isTrue);
      expect(result.stdout, contains('/data/data/com.termux/files/usr/bin'));
    });

    testWidgets('9. executeCommand - timeout test (sleep)', (tester) async {
      // Test the 10 second timeout
      final stopwatch = Stopwatch()..start();
      final result = await bridge.executeCommand('sleep 15', background: true);
      stopwatch.stop();

      print('⏱️ Timeout test:');
      print('   Duration: ${stopwatch.elapsedMilliseconds}ms');
      print('   Result: ${result.success ? "success" : "timeout/failure"}');

      // Should time out within 15 seconds (we set a 10 second timeout)
      expect(stopwatch.elapsed.inSeconds, lessThanOrEqualTo(15));
    });

    testWidgets('10. isFlutterInstalled - check the Flutter installation', (tester) async {
      final flutterOk = await bridge.isFlutterInstalled();

      print('🎯 Flutter installation: ${flutterOk ? "✅ installed" : "⚠️ not installed"}');
      // Flutter is optional (it may not be installed yet)
    });
  });

  group('📝 Test summary', () {
    testWidgets('Show test result summary', (tester) async {
      print('\n' + '=' * 50);
      print('🎉 All Termux Bridge E2E tests finished!');
      print('=' * 50);
      print('If all tests passed, the Termux integration works.');
      print('If a test failed, fix it based on the error message.');
      print('=' * 50 + '\n');
    });
  });
}
