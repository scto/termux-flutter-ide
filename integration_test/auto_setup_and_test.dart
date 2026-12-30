import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:termux_flutter_ide/termux/termux_bridge.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';

/// Sets up the Termux environment automatically and runs the tests
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late TermuxBridge termuxBridge;
  late SSHService sshService;

  setUpAll(() async {
    termuxBridge = TermuxBridge();
    sshService = SSHService(termuxBridge);
  });

  tearDownAll(() async {
    await sshService.disconnect();
  });

  group('Automatic Termux environment setup', () {
    test('Step 1: check and start Termux', () async {
      print('\n📱 Checking Termux...');

      final isInstalled = await termuxBridge.isTermuxInstalled();
      expect(isInstalled, true);
      print('✅ Termux is installed');

      final uid = await termuxBridge.getTermuxUid();
      print('✅ Termux UID: $uid');

      // Check the external apps permission
      print('\n🔍 Checking the allow-external-apps permission...');
      final status = await termuxBridge.checkExternalAppsAllowed();
      print('  Status: $status');

      if (status != ExternalAppsStatus.allowed) {
        print('⚠️ allow-external-apps is not enabled (status: $status)');
        print('📱 Trying to open Termux and request the permission...');

        await termuxBridge.openTermux();
        await Future.delayed(const Duration(seconds: 3));

        print('💡 Please enable the "Allow external apps" setting in Termux manually');
        print('   Settings path: Settings → Allow external apps');

        // Wait for the user to change the setting
        print('⏳ Waiting 10 seconds for you to change the setting...');
        await Future.delayed(const Duration(seconds: 10));
      } else {
        print('✅ allow-external-apps is enabled');
      }
    });

    test('Step 2: set up SSH automatically', () async {
      print('\n🔐 Starting automatic SSH setup...');

      // Open Termux
      print('📱 Opening Termux...');
      await termuxBridge.openTermux();
      await Future.delayed(const Duration(seconds: 2));

      // Run the automatic setup
      print('⚙️ Running setupTermuxSSH...');
      final setupResult = await termuxBridge.setupTermuxSSH();

      print('📊 Setup result:');
      print('  Success: ${setupResult.success}');
      print('  Exit code: ${setupResult.exitCode}');
      print('  Stdout: ${setupResult.stdout}');
      if (setupResult.stderr.isNotEmpty) {
        print('  Stderr: ${setupResult.stderr}');
      }

      if (setupResult.success) {
        print('✅ SSH set up successfully!');
      } else {
        print('⚠️ Automatic setup may have failed, trying manual commands...');

        // Run the setup commands manually
        print('\n📝 Installing openssh manually...');
        final installResult = await termuxBridge.executeCommand(
          'pkg install openssh -y'
        );
        print('  Install result: ${installResult.success}');

        print('\n📝 Starting sshd...');
        final sshdResult = await termuxBridge.executeCommand('sshd');
        print('  Start result: ${sshdResult.success}');
      }

      // Wait for sshd to start
      print('\n⏳ Waiting 5 seconds for sshd to start...');
      await Future.delayed(const Duration(seconds: 5));
    });

    test('Step 3: verify the SSH connection', () async {
      print('\n🔐 Testing the SSH connection...');

      try {
        await sshService.connect();
        expect(sshService.isConnected, true);
        print('✅ SSH connected!');

        // Run a test command
        final result = await sshService.executeWithDetails('whoami');
        print('  Username: ${result.stdout.trim()}');

      } catch (e) {
        print('❌ SSH connection failed: $e');

        // Diagnose
        print('\n🔍 Diagnosing the problem...');

        // Check whether sshd is running
        final checkSshd = await termuxBridge.executeCommand(
          'pgrep sshd && echo "running" || echo "not running"'
        );
        print('  sshd status: ${checkSshd.stdout.trim()}');

        // Check the port
        final checkPort = await termuxBridge.executeCommand(
          'netstat -tuln 2>/dev/null | grep 8022 || echo "port not listening"'
        );
        print('  Port 8022: ${checkPort.stdout.trim()}');

        // Try restarting sshd
        print('\n🔄 Trying to restart sshd...');
        await termuxBridge.executeCommand('pkill sshd');
        await Future.delayed(const Duration(seconds: 1));
        await termuxBridge.executeCommand('sshd');
        await Future.delayed(const Duration(seconds: 3));

        // Retry the connection
        print('🔄 Retrying the SSH connection...');
        await sshService.connect();

        if (sshService.isConnected) {
          print('✅ Retry succeeded!');
        } else {
          print('❌ Retry failed');
          rethrow;
        }
      }
    });

    test('Step 4: test basic command execution', () async {
      print('\n⚡ Testing command execution...');

      // Test TermuxBridge
      print('\n1️⃣ Testing TermuxBridge:');
      final bridgeResult = await termuxBridge.executeCommand('echo "Hello from Bridge"');
      print('  Success: ${bridgeResult.success}');
      print('  Output: ${bridgeResult.stdout.trim()}');

      if (bridgeResult.success) {
        print('  ✅ TermuxBridge works');
      } else {
        print('  ❌ TermuxBridge still has problems');
        print('  Make sure "allow-external-apps" is enabled in the Termux settings');
      }

      // Test SSH
      print('\n2️⃣ Testing SSH:');
      final sshResult = await sshService.executeWithDetails('echo "Hello from SSH"');
      print('  Exit code: ${sshResult.exitCode}');
      print('  Output: ${sshResult.stdout.trim()}');

      if (sshResult.exitCode == 0) {
        print('  ✅ SSH works');
      } else {
        print('  ❌ SSH still has problems');
      }
    });

    test('Step 5: check the Flutter installation', () async {
      print('\n🦋 Checking Flutter status...');

      final flutterCheck = await termuxBridge.executeCommand('which flutter');

      if (flutterCheck.exitCode == 0) {
        print('✅ Flutter installed: ${flutterCheck.stdout.trim()}');

        final versionCheck = await termuxBridge.executeCommand('flutter --version');
        print('\n📌 Flutter version:');
        print(versionCheck.stdout);
      } else {
        print('⚠️ Flutter is not installed');
        print('\n💡 Installation hints:');
        print('  1. Run in Termux:');
        print('     curl -fsSL https://raw.githubusercontent.com/ImL1s/termux-flutter-wsl/main/install.sh | bash');
        print('  2. Or see: https://github.com/ImL1s/termux-flutter-wsl');
      }
    });
  });

  group('Run the full test suite', () {
    test('Run all core service tests', () async {
      print('\n🎯 Starting the full test run...\n');

      // 1. TermuxBridge test
      print('[Test 1/3] TermuxBridge command execution');
      final whoami = await termuxBridge.executeCommand('whoami');
      expect(whoami.success, true, reason: 'TermuxBridge should be able to run commands');
      print('  ✓ whoami: ${whoami.stdout.trim()}');

      final pwd = await termuxBridge.executeCommand('pwd');
      expect(pwd.success, true);
      print('  ✓ pwd: ${pwd.stdout.trim()}');

      // 2. SSH test
      print('\n[Test 2/3] SSH service');
      expect(sshService.isConnected, true, reason: 'SSH should be connected');

      final sshWhoami = await sshService.executeWithDetails('whoami');
      expect(sshWhoami.exitCode, 0);
      print('  ✓ SSH whoami: ${sshWhoami.stdout.trim()}');

      final home = await sshService.executeWithDetails('echo \$HOME');
      expect(home.stdout.contains('/data/data/com.termux/files/home'), true);
      print('  ✓ HOME: ${home.stdout.trim()}');

      // 3. File operation test
      print('\n[Test 3/3] File operations');
      final testFile = '~/test_auto_${DateTime.now().millisecondsSinceEpoch}.txt';
      final testContent = 'Auto setup test ${DateTime.now()}';

      final writeResult = await termuxBridge.executeCommand(
        'echo "$testContent" > $testFile'
      );
      expect(writeResult.success, true);

      final readResult = await termuxBridge.executeCommand('cat $testFile');
      expect(readResult.stdout.trim(), testContent);
      print('  ✓ File read/write works');

      await termuxBridge.executeCommand('rm -f $testFile');
      print('  ✓ File cleanup done');

      print('\n🎉 All core service tests passed!');
    }, timeout: const Timeout(Duration(minutes: 2)));
  });
}
