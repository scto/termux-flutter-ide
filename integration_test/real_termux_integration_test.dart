import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:termux_flutter_ide/termux/termux_bridge.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';
import 'package:termux_flutter_ide/git/git_service.dart';

/// Real Termux integration tests - interact with Termux directly on a physical device
///
/// Prerequisites:
/// - Termux is installed and running on the device
/// - SSH is configured (openssh installed, password set to 'termux', sshd running)
/// - (Optional) Flutter is installed in Termux
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late TermuxBridge termuxBridge;
  late SSHService sshService;

  setUpAll(() async {
    print('\n🔧 Initializing test environment...');
    termuxBridge = TermuxBridge();
    sshService = SSHService(termuxBridge);
    print('✅ Initialization done\n');
  });

  tearDownAll(() async {
    print('\n🧹 Cleaning up test environment...');
    await sshService.disconnect();
    print('✅ Cleanup done\n');
  });

  group('[Core service test 1] TermuxBridge - Android Intent communication', () {
    test('1.1 Check whether Termux is installed', () async {
      print('\n📱 Checking Termux installation...');
      final isInstalled = await termuxBridge.isTermuxInstalled();

      expect(isInstalled, true, reason: 'Termux must be installed on the device');
      print('✅ Termux is installed');
    });

    test('1.2 Get the Termux UID', () async {
      print('\n🔢 Getting the Termux UID...');
      final uid = await termuxBridge.getTermuxUid();

      expect(uid, isNotNull);
      expect(uid! >= 10000, true, reason: 'The Android UID should be >= 10000');
      print('✅ Termux UID: $uid');
    });

    test('1.3 Run a simple command - whoami', () async {
      print('\n👤 Running whoami...');
      final result = await termuxBridge.executeCommand('whoami');

      print('  📊 Result:');
      print('    Success: ${result.success}');
      print('    Exit code: ${result.exitCode}');
      print('    Stdout: ${result.stdout.trim()}');

      expect(result.success, true, reason: 'The command should succeed');
      expect(result.exitCode, 0, reason: 'The exit code should be 0');
      expect(result.stdout.isNotEmpty, true, reason: 'stdout should not be empty');
      print('✅ whoami succeeded, user: ${result.stdout.trim()}');
    });

    test('1.4 Test Base64 command encoding (core TermuxBridge mechanism)', () async {
      print('\n🔐 Testing Base64 encoding...');
      final testString = 'Flutter IDE Test ${DateTime.now()}';
      final result = await termuxBridge.executeCommand(
        'echo "$testString" | base64 | base64 -d'
      );

      expect(result.success, true);
      expect(result.stdout.trim(), testString);
      print('✅ Base64 encode/decode test passed');
    });

    test('1.5 Check the Flutter installation', () async {
      print('\n🦋 Checking Flutter...');
      final result = await termuxBridge.executeCommand('which flutter');

      print('  📍 Flutter check result:');
      print('    Exit code: ${result.exitCode}');
      print('    Stdout: ${result.stdout.trim()}');

      if (result.exitCode == 0) {
        print('✅ Flutter installed: ${result.stdout.trim()}');

        // Get the version
        final versionResult = await termuxBridge.executeCommand('flutter --version');
        print('  📌 Flutter version:\n${versionResult.stdout}');
      } else {
        print('⚠️ Flutter is not installed or not on PATH');
      }
    });

    test('1.6 Test file operations', () async {
      print('\n📁 Testing file create, write and read...');
      final testFile = '~/test_flutter_ide_${DateTime.now().millisecondsSinceEpoch}.txt';
      final testContent = 'Integration Test at ${DateTime.now()}';

      // Write
      final writeResult = await termuxBridge.executeCommand(
        'echo "$testContent" > $testFile'
      );
      expect(writeResult.success, true, reason: 'Writing should succeed');

      // Read
      final readResult = await termuxBridge.executeCommand('cat $testFile');
      expect(readResult.success, true, reason: 'Reading should succeed');
      expect(readResult.stdout.trim(), testContent, reason: 'The content should match');

      // Clean up
      await termuxBridge.executeCommand('rm -f $testFile');

      print('✅ File operation test passed');
    });
  });

  group('[Core service test 2] SSHService - SSH connection and command execution', () {
    test('2.1 SSH connection to Termux', () async {
      print('\n🔐 Trying SSH connection...');
      print('  Target: 127.0.0.1:8022');

      try {
        await sshService.connect();
        expect(sshService.isConnected, true, reason: 'SSH should connect');
        print('✅ SSH connected!');
      } catch (e) {
        print('❌ SSH connection failed: $e');
        print('  Hint: make sure Termux SSH is configured:');
        print('    1. pkg install openssh');
        print('    2. passwd (set the password to "termux")');
        print('    3. sshd');
        rethrow;
      }
    });

    test('2.2 SSH command - pwd', () async {
      print('\n📂 Testing SSH command execution (pwd)...');
      final result = await sshService.executeWithDetails('pwd');

      print('  📊 Result:');
      print('    Exit code: ${result.exitCode}');
      print('    Stdout: ${result.stdout.trim()}');

      expect(result.exitCode, 0);
      expect(result.stdout.contains('/data/data/com.termux/files/home'), true);
      print('✅ SSH command succeeded');
    });

    test('2.3 SSH command - environment variables', () async {
      print('\n🌍 Checking Termux environment variables...');
      final homeResult = await sshService.executeWithDetails('echo \$HOME');
      final pathResult = await sshService.executeWithDetails('echo \$PATH');

      print('  HOME: ${homeResult.stdout.trim()}');
      print('  PATH: ${pathResult.stdout.trim()}');

      expect(homeResult.stdout.contains('/data/data/com.termux/files/home'), true);
      print('✅ Environment variables are correct');
    });

    test('2.4 SSH exit codes', () async {
      print('\n⚡ Testing command exit codes...');

      // Successful command
      final successResult = await sshService.executeWithDetails('true');
      expect(successResult.exitCode, 0, reason: 'The true command should return 0');
      print('  ✓ Exit code of successful command: ${successResult.exitCode}');

      // Failing command
      final failResult = await sshService.executeWithDetails('false');
      expect(failResult.exitCode, isNot(0), reason: 'The false command should return non-zero');
      print('  ✓ Exit code of failing command: ${failResult.exitCode}');

      print('✅ Exit code test passed');
    });

    test('2.5 SSH complex commands', () async {
      print('\n🔗 Testing complex commands (pipes, redirects)...');
      final result = await sshService.executeWithDetails(
        'echo "test1\ntest2\ntest3" | grep test2'
      );

      expect(result.exitCode, 0);
      expect(result.stdout.trim(), 'test2');
      print('✅ Complex command succeeded');
    });
  });

  group('[Core service test 3] Git service integration', () {
    late GitService gitService;

    setUp(() {
      gitService = GitService(sshService);
    });

    test('3.1 Check whether Git is available', () async {
      print('\n🔍 Checking Git installation...');
      final result = await sshService.executeWithDetails('git --version');

      if (result.exitCode == 0) {
        print('✅ Git installed: ${result.stdout.trim()}');
      } else {
        print('⚠️ Git is not installed, skipping Git tests');
        print('  Install command: pkg install git');
      }
    });

    test('3.2 Test Git repository operations', () async {
      print('\n📦 Testing Git repository operations...');
      final testDir = '/data/data/com.termux/files/home/git_test_${DateTime.now().millisecondsSinceEpoch}';

      try {
        // Create a directory and initialize git
        await sshService.executeWithDetails('mkdir -p $testDir');
        await sshService.executeWithDetails('cd $testDir && git init');
        await sshService.executeWithDetails('cd $testDir && git config user.email "test@test.com"');
        await sshService.executeWithDetails('cd $testDir && git config user.name "Test User"');

        // Test isGitRepository
        final isRepo = await gitService.isGitRepository(testDir);
        expect(isRepo, true);
        print('  ✓ isGitRepository detected the repository');

        // Test getCurrentBranch
        final branch = await gitService.getCurrentBranch(testDir);
        expect(branch.isNotEmpty, true);
        print('  ✓ Current branch: $branch');

        // Test getStatus
        final status = await gitService.getStatus(testDir);
        print('  ✓ Got git status');

        print('✅ Git service test passed');
      } finally {
        // Clean up
        await sshService.executeWithDetails('rm -rf $testDir');
      }
    });
  });

  group('[End-to-end test] Full flow: create a Flutter project', () {
    test('E2E: create project → verify structure → run pub get', () async {
      print('\n🚀 Starting end-to-end test...');
      final projectName = 'test_e2e_${DateTime.now().millisecondsSinceEpoch}';
      final projectPath = '/data/data/com.termux/files/home/$projectName';

      // Check whether Flutter is available
      final flutterCheck = await termuxBridge.executeCommand('which flutter');
      if (flutterCheck.exitCode != 0) {
        print('⚠️ Flutter is not installed, skipping E2E test');
        print('  Install Flutter: see the termux-flutter-wsl project');
        return;
      }

      try {
        // Step 1: create the project
        print('\n1️⃣ Creating Flutter project...');
        print('  Project name: $projectName');
        print('  Project path: $projectPath');

        final createResult = await termuxBridge.executeCommand(
          'cd ~ && flutter create $projectName',
        );

        if (createResult.exitCode != 0) {
          print('❌ flutter create failed:');
          print('  Stderr: ${createResult.stderr}');
          fail('flutter create failed');
        }

        print('✅ Project created');

        // Step 2: verify the file structure
        print('\n2️⃣ Verifying project files...');
        final files = ['pubspec.yaml', 'lib/main.dart', 'README.md'];

        for (final file in files) {
          final result = await termuxBridge.executeCommand(
            'test -f $projectPath/$file && echo "exists" || echo "missing"'
          );
          expect(result.stdout.trim(), 'exists', reason: '$file should exist');
          print('  ✓ $file');
        }
        print('✅ Project structure is correct');

        // Step 3: read main.dart
        print('\n3️⃣ Checking main.dart contents...');
        final mainDart = await sshService.executeWithDetails(
          'head -30 $projectPath/lib/main.dart'
        );

        expect(mainDart.stdout.contains('void main()'), true);
        expect(mainDart.stdout.contains('runApp'), true);
        print('✅ main.dart contents are correct');

        // Step 4: run pub get
        print('\n4️⃣ Running flutter pub get...');
        final pubGetResult = await termuxBridge.executeCommand(
          'cd $projectPath && flutter pub get',
        );

        if (pubGetResult.exitCode == 0) {
          print('✅ pub get succeeded');
        } else {
          print('⚠️ pub get failed (possibly a network problem):');
          print('  ${pubGetResult.stderr}');
        }

        // Step 5: verify the .dart_tool directory
        print('\n5️⃣ Verifying the effect of pub get...');
        final dartToolCheck = await termuxBridge.executeCommand(
          'test -d $projectPath/.dart_tool && echo "exists" || echo "missing"'
        );

        if (dartToolCheck.stdout.contains('exists')) {
          print('✅ .dart_tool directory created');
        }

        print('\n🎉 End-to-end test finished!');
        print('  The project was created and initialized');

      } finally {
        // Clean up
        print('\n6️⃣ Cleaning up test project...');
        await termuxBridge.executeCommand('rm -rf $projectPath');
        print('✅ Cleanup done');
      }
    }, timeout: const Timeout(Duration(minutes: 5)));
  });

  group('[Performance and stability tests]', () {
    test('Run several commands in a row', () async {
      print('\n⚡ Testing consecutive command execution...');

      for (int i = 1; i <= 10; i++) {
        final result = await termuxBridge.executeCommand('echo "Test $i"');
        expect(result.success, true);
        expect(result.stdout.trim(), 'Test $i');
      }

      print('✅ 10 consecutive commands succeeded');
    });

    test('SSH connection stability', () async {
      print('\n🔄 Testing SSH connection stability...');

      // Disconnect and reconnect
      await sshService.disconnect();
      expect(sshService.isConnected, false);

      await sshService.connect();
      expect(sshService.isConnected, true);

      print('✅ SSH reconnect succeeded');
    });
  });
}
