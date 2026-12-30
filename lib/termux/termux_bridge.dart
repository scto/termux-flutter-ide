import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:async';
import 'dart:convert'; // For utf8

/// Termux allow-external-apps setting status
enum ExternalAppsStatus {
  /// External apps may run commands
  allowed,

  /// External apps may not run commands
  notAllowed,

  /// Unknown (check failed)
  unknown,
}

/// Termux Bridge - service that talks to the Termux app
///
/// Runs commands via Android Intents through Termux:API or the RunCommandService
class TermuxBridge {
  static const MethodChannel _channel =
      MethodChannel('termux_flutter_ide/termux');

  static final TermuxBridge _instance = TermuxBridge._internal();

  factory TermuxBridge() => _instance;

  TermuxBridge._internal();

  /// Checks whether Termux is installed
  Future<bool> isTermuxInstalled() async {
    try {
      final result = await _channel.invokeMethod<bool>('isTermuxInstalled');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Runs a Termux command
  ///
  /// [command] - the command to run
  /// [workingDirectory] - working directory (optional)
  /// [background] - whether to run in the background
  Future<TermuxResult> executeCommand(
    String command, {
    String? workingDirectory,
    bool background = true,
  }) async {
    try {
      // Use bash -l (login shell) to ensure .bashrc is sourced.
      // We use Base64 encoding to avoid all quoting issues and ensure complex commands run correctly.
      // This solves issues with nested quotes in SSH commands and other complex scripts.
      final encodedCommand = base64.encode(utf8.encode(command));
      final envCommand =
          "/data/data/com.termux/files/usr/bin/bash -l -c 'eval \$(echo $encodedCommand | base64 -d)'";

      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'executeCommand',
        {
          'command': envCommand,
          'workingDirectory': workingDirectory,
          'background': background,
        },
      ).timeout(const Duration(seconds: 120), onTimeout: () {
        return {
          'success': false,
          'exitCode': -1,
          'stdout': '',
          'stderr':
              'Command timed out after 120 seconds. Check allow-external-apps in Termux or if the command is still running.'
        };
      });

      return TermuxResult.fromMap(result ?? {});
    } on PlatformException catch (e) {
      return TermuxResult(
        success: false,
        exitCode: -1,
        stdout: '',
        stderr: e.message ?? 'Unknown error',
      );
    }
  }

  /// Runs a Flutter command
  Future<TermuxResult> runFlutterCommand(String subCommand) {
    return executeCommand('flutter $subCommand');
  }

  /// Runs flutter run
  Future<TermuxResult> flutterRun({String? target}) {
    final cmd = target != null ? 'flutter run -t $target' : 'flutter run';
    return executeCommand(cmd, background: true);
  }

  /// Runs flutter build apk
  Future<TermuxResult> flutterBuildApk({bool release = true}) {
    final mode = release ? '--release' : '--debug';
    return executeCommand('flutter build apk $mode');
  }

  /// Runs flutter doctor
  Future<TermuxResult> flutterDoctor() {
    return executeCommand('flutter doctor');
  }

  Future<String?> getTermuxPrefix() async {
    try {
      final String? prefix = await _channel.invokeMethod('getTermuxPrefix');
      return prefix;
    } on PlatformException catch (e) {
      debugPrint("Failed to get Termux prefix: '${e.message}'.");
      return null;
    }
  }

  Future<int?> getTermuxUid() async {
    try {
      final int? uid = await _channel.invokeMethod('getTermuxUid');
      return uid;
    } on PlatformException catch (e) {
      debugPrint("Failed to get Termux UID: '${e.message}'.");
      return null;
    }
  }

  /// Checks whether Termux allows external apps to run commands
  ///
  /// Determined by running a simple test command:
  /// - if the command succeeds (exit 0), allow-external-apps is enabled
  /// - if it times out or returns -1, allow-external-apps is not enabled
  /// This is a prerequisite for the Termux RUN_COMMAND API
  Future<ExternalAppsStatus> checkExternalAppsAllowed() async {
    try {
      // Run the simplest possible command to test whether RUN_COMMAND works
      // If allow-external-apps is not enabled, this command times out
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'executeCommand',
        {
          'command': 'echo __TERMUX_TEST_OK__',
          'workingDirectory': null,
          'background': true,
        },
      ).timeout(const Duration(seconds: 5), onTimeout: () {
        // A timeout means Termux did not answer, most likely allow-external-apps is not enabled
        return {'exitCode': -999, 'stdout': '', 'stderr': 'timeout'};
      });

      final exitCode = result?['exitCode'] as int? ?? -1;
      final stdout = result?['stdout'] as String? ?? '';

      // If the command succeeded and printed the expected string, allow-external-apps is enabled
      if (exitCode == 0 && stdout.contains('__TERMUX_TEST_OK__')) {
        return ExternalAppsStatus.allowed;
      } else if (exitCode == -999 || exitCode == -1) {
        // A timeout or missing result means allow-external-apps is not enabled
        return ExternalAppsStatus.notAllowed;
      } else {
        // Other cases (e.g. Termux not installed)
        return ExternalAppsStatus.unknown;
      }
    } on PlatformException catch (e) {
      debugPrint('Failed to check allow-external-apps: $e');
      // A PlatformException usually means Termux is not installed or a permission problem
      return ExternalAppsStatus.unknown;
    } catch (e) {
      debugPrint('Failed to check allow-external-apps: $e');
      return ExternalAppsStatus.unknown;
    }
  }

  /// Enables the allow-external-apps setting
  ///
  /// Adds the setting to termux.properties and reloads the settings
  Future<TermuxResult> enableExternalApps() {
    return executeCommand(
      'mkdir -p ~/.termux && '
      'grep -q "allow-external-apps" ~/.termux/termux.properties 2>/dev/null && '
      'sed -i "s/allow-external-apps=.*/allow-external-apps=true/" ~/.termux/termux.properties || '
      'echo "allow-external-apps=true" >> ~/.termux/termux.properties; '
      'termux-reload-settings 2>/dev/null || true',
      background: true,
    );
  }

  Future<bool> checkTermuxPrefix() async {
    try {
      // Check whether /data/data/com.termux/files/usr/bin exists
      final result = await executeCommand(
        'ls -d "/data/data/com.termux/files/usr/bin" >/dev/null 2>&1',
        background: true,
      );
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Checks the SSH service status
  ///
  /// Returns 0 if the service is running (something listens on port 9022)
  Future<bool> checkSSHServiceStatus() async {
    try {
      // Use ss or netstat to check port 9022
      // Note: Android 10+ restricts netstat/ss output; normal permissions may not show other processes' ports
      // but checking our own process (Termux) should work, or try pgrep sshd

      // Try pgrep sshd
      final pgrepResult = await executeCommand('pgrep sshd', background: true);
      if (pgrepResult.exitCode == 0 && pgrepResult.stdout.trim().isNotEmpty) {
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Opens the Termux app
  Future<bool> openTermux() async {
    try {
      final result = await _channel.invokeMethod<bool>('openTermux');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to open Termux: ${e.message}');
      return false;
    }
  }

  /// Opens the Termux "Display over other apps" settings page
  Future<bool> openTermuxSettings() async {
    try {
      final result = await _channel.invokeMethod<bool>('openTermuxSettings');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to open Termux settings: ${e.message}');
      return false;
    }
  }

  /// Returns the installer source of Termux
  ///
  /// Used to detect an installation from Google Play (no RUN_COMMAND support)
  Future<String?> getTermuxPackageInstaller() async {
    try {
      return await _channel.invokeMethod<String>('getTermuxPackageInstaller');
    } on PlatformException catch (e) {
      debugPrint('Failed to get Termux installer: ${e.message}');
      return null;
    }
  }

  /// Checks whether a specific Android permission is granted
  Future<bool> checkPermission(String permission) async {
    try {
      final bool granted = await _channel.invokeMethod('checkPermission', {
        'permission': permission,
      });
      return granted;
    } catch (e) {
      return false;
    }
  }

  /// Opens the Termux app
  ///
  /// Used to open Termux after copying a command so the user can paste it right away
  Future<bool> launchTermux() async {
    try {
      final bool success = await _channel.invokeMethod('openTermux');
      return success;
    } on PlatformException catch (e) {
      debugPrint('Failed to launch Termux: ${e.message}');
      return false;
    }
  }

  /// Opens the battery optimization settings page
  ///
  /// There the user can add Termux to the battery optimization whitelist
  /// so the system does not kill the Termux service
  Future<bool> openBatteryOptimizationSettings() async {
    try {
      final result =
          await _channel.invokeMethod<bool>('openBatteryOptimizationSettings');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to open battery optimization settings: ${e.message}');
      return false;
    }
  }

  /// Checks whether Termux has the "Display over other apps" permission
  ///
  /// Android 10+ needs this permission to start the foreground terminal automatically
  Future<bool> canDrawOverlays() async {
    try {
      final result = await _channel.invokeMethod<bool>('canDrawOverlays');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check draw overlays permission: ${e.message}');
      return false;
    }
  }

  /// Sets up the Termux SSH environment automatically (auto-bootstrap)
  ///
  /// Runs: pkg update && pkg install openssh && passwd -d && sshd
  /// Note: for unattended setup this uses chpasswd to set a default password.
  /// chpasswd can set the password via stdin without a TTY.
  ///
  /// MVP strategy: start SSHD (the user must set a password manually first)
  Future<TermuxResult> setupTermuxSSH() {
    // Comprehensive SSH setup command that:
    // 1. Installs openssh
    // 2. Enables PasswordAuthentication in sshd_config
    // 3. Sets password to "termux" using passwd
    // 4. Generates host keys
    // 5. Restarts sshd
    const cmd =
        // Install openssh
        'pkg install -y openssh 2>/dev/null || apt-get install -y openssh 2>/dev/null; '
        // Enable PasswordAuthentication in sshd_config
        'SSHD_CONFIG="\$PREFIX/etc/ssh/sshd_config"; '
        'if [ -f "\$SSHD_CONFIG" ]; then '
        '  sed -i "s/^#*PasswordAuthentication.*/PasswordAuthentication yes/" "\$SSHD_CONFIG" 2>/dev/null || true; '
        '  grep -q "^PasswordAuthentication" "\$SSHD_CONFIG" || echo "PasswordAuthentication yes" >> "\$SSHD_CONFIG"; '
        'fi; '
        // Set password using printf (more reliable than chpasswd)
        'printf "termux\\ntermux\\n" | passwd 2>/dev/null || true; '
        // Generate host keys if missing
        'ssh-keygen -A 2>/dev/null || true; '
        // Restart sshd (kill existing and start fresh) with confirmation
        'pkill sshd 2>/dev/null; sleep 1; sshd && '
        // Verify SSHD is running on port 8022
        '(sleep 1; ss -tlnp 2>/dev/null | grep -q ":8022" && echo "SSHD_STARTED=SUCCESS" || echo "SSHD_STARTED=FAILED")';

    return executeCommand(cmd, background: true);
  }

  /// Runs termux-setup-storage
  Future<TermuxResult> setupStorage() {
    return executeCommand('termux-setup-storage', background: true);
  }

  /// Installs Flutter (using the termux-flutter-wsl script)
  ///
  /// This runs the install script directly in Termux via an Intent,
  /// so Flutter can be installed without an SSH connection.
  Future<TermuxResult> installFlutter() {
    const installScript =
        'https://raw.githubusercontent.com/ImL1s/termux-flutter-wsl/master/install_flutter_complete.sh';
    // Ensure termux-tools is installed (for termux-fix-shebang) and git/curl.
    // Then run the install script.
    // Finally, explicitly run termux-fix-shebang on the flutter directory to ensure
    // all scripts (including the main flutter wrapper and dart) have correct paths.
    const cmd = 'termux-wake-lock; '
        'pkg update -y && pkg install -y termux-tools git curl wget unzip; '
        'cd /data/data/com.termux/files/home && '
        'curl -sLf "$installScript" -o install_flutter_temp.sh && '
        'echo "Running install script with auto-confirm..." && '
        'echo y | bash install_flutter_temp.sh && '
        'rm install_flutter_temp.sh; '
        'echo "Fixing shebangs..."; '
        'termux-fix-shebang "\$PREFIX/opt/flutter/bin/flutter"; '
        'termux-fix-shebang "\$PREFIX/opt/flutter/bin/dart"; '
        'find "\$PREFIX/opt/flutter/bin" -type f -exec termux-fix-shebang {} \\;; '
        'echo "Flutter installation and fix complete."; '
        'termux-wake-unlock';
    return executeCommand(cmd, background: true);
  }

  /// Checks whether Flutter is installed
  Future<bool> isFlutterInstalled() async {
    // Strictly check for a working flutter binary.
    // We try to run flutter --version and verify exitCode is 0 and output contains 'Flutter'.
    // We redirect stderr to stdout to catch "not found" or other execution errors as well.
    final result =
        await executeCommand('flutter --version 2>&1', background: true);
    debugPrint(
        'TERMUX_BRIDGE_DEBUG: flutter check -> code=${result.exitCode}, out=${result.stdout}, err=${result.stderr}');
    return result.exitCode == 0 && result.stdout.contains('Flutter');
  }

  /// Sends a command to Termux and returns its output as a stream
  ///
  /// Uses a TCP socket bridge:
  /// 1. Start a local ServerSocket
  /// 2. Wrap the command in a Bash TCP redirection
  /// 3. Termux writes stdout/stderr to the socket while running
  Stream<String> executeCommandStream(String command,
      {String? workingDirectory}) async* {
    ServerSocket? server;
    try {
      // 1. Start the local server
      server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;

      // 2. Wrap the command
      // No need to add PATH here, executeCommand now uses bash -l
      // No need for & here: executeCommand should wait for the command to finish (its output goes to TCP)
      // With &, the bash -l process would exit immediately and could kill the child or close the socket too early
      final robustCommand = '($command) > /dev/tcp/127.0.0.1/$port 2>&1';

      // 3. Run the command
      executeCommand(robustCommand,
          workingDirectory: workingDirectory, background: true);

      // 4. Wait for the connection
      // Set a timeout (raised to 15 seconds because Termux may start slowly)
      await for (final socket
          in server.timeout(const Duration(seconds: 15), onTimeout: (sink) {
        sink.addError('Connection timeout: Termux did not connect back.');
      })) {
        // Handle connection data
        // transform socket data to string
        yield* socket.cast<List<int>>().transform(utf8.decoder);

        // Usually one connection per command, closed when done
        await socket.close();
        break; // Accept only one connection
      }
    } catch (e) {
      yield 'Error: $e';
    } finally {
      await server?.close();
    }
  }

  /// Repairs the Termux environment (mirrors, pkg, shebangs)
  /// This can take a while
  Future<void> fixTermuxEnvironment() async {
    debugPrint('Starting Termux Environment Fix...');
    try {
      // 1. Fix Mirrors
      await executeCommand(
          "echo 'deb https://grimler.se/termux/termux-main stable main' > \$PREFIX/etc/apt/sources.list",
          background: true);

      // 2. Update & Install
      await executeCommand("pkg update -y", background: true);
      await executeCommand("pkg install -y termux-tools", background: true);

      // 3. Fix Shebang
      await executeCommand(
          "termux-fix-shebang \$PREFIX/opt/flutter/bin/flutter",
          background: true);
      await executeCommand("termux-fix-shebang \$PREFIX/opt/flutter/bin/dart",
          background: true);
      debugPrint('Termux Environment Fix Completed.');
    } catch (e) {
      debugPrint('Error during Termux fix: $e');
    }
  }
}

/// Result of a Termux command
class TermuxResult {
  final bool success;
  final int exitCode;
  final String stdout;
  final String stderr;

  const TermuxResult({
    required this.success,
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  factory TermuxResult.fromMap(Map<dynamic, dynamic> map) {
    return TermuxResult(
      success: map['success'] as bool? ?? false,
      exitCode: map['exitCode'] as int? ?? -1,
      stdout: map['stdout'] as String? ?? '',
      stderr: map['stderr'] as String? ?? '',
    );
  }

  @override
  String toString() {
    return 'TermuxResult(success: $success, exitCode: $exitCode, stdout: $stdout, stderr: $stderr)';
  }
}
