import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../termux/ssh_service.dart';
import '../termux/x11_service.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';
import '../termux/termux_providers.dart'; // import termuxBridgeProvider

/// Setup steps
enum SetupStep {
  welcome,
  environmentCheck, // New: check all prerequisites before starting
  termux, // Check if Termux app is installed
  termuxPermission, // Enable allow-external-apps in Termux (Prerequisite for Bridge)
  dependencies, // New: Fix environment (pkg upgrade) and install Git
  ssh,
  flutter,
  x11, // Optional, can be done later, but good to check
  complete,
}

/// Setup state
class SetupState {
  final SetupStep currentStep;
  final bool isTermuxInstalled;
  final bool isSSHConnected;
  final bool isGitInstalled;
  final bool isFlutterInstalled;
  final bool isX11Installed;
  final bool isInstalling;
  final String? installLog;

  const SetupState({
    this.currentStep = SetupStep.welcome,
    this.isTermuxInstalled = false,
    this.isSSHConnected = false,
    this.isGitInstalled = false,
    this.isFlutterInstalled = false,
    this.isX11Installed = false,
    this.isInstalling = false,
    this.installLog,
  });

  SetupState copyWith({
    SetupStep? currentStep,
    bool? isTermuxInstalled,
    bool? isSSHConnected,
    bool? isGitInstalled,
    bool? isFlutterInstalled,
    bool? isX11Installed,
    bool? isInstalling,
    String? installLog,
  }) {
    return SetupState(
      currentStep: currentStep ?? this.currentStep,
      isTermuxInstalled: isTermuxInstalled ?? this.isTermuxInstalled,
      isSSHConnected: isSSHConnected ?? this.isSSHConnected,
      isGitInstalled: isGitInstalled ?? this.isGitInstalled,
      isFlutterInstalled: isFlutterInstalled ?? this.isFlutterInstalled,
      isX11Installed: isX11Installed ?? this.isX11Installed,
      isInstalling: isInstalling ?? this.isInstalling,
      installLog: installLog ?? this.installLog,
    );
  }
}

/// Setup Service Notifier
class SetupService extends Notifier<SetupState> {
  @override
  SetupState build() => const SetupState();

  /// Check overall environment status
  Future<void> checkEnvironment() async {
    final sshService = ref.read(sshServiceProvider);
    final x11Service = ref.read(x11ServiceProvider);
    final termuxBridge = ref.read(termuxBridgeProvider);

    // Auto-reconnect SSH if needed
    if (!sshService.isConnected) {
      try {
        await sshService.connect();

        if (!sshService.isConnected) {
          debugPrint('SetupService: SSH check failed. Bootstrapping...');
          await sshService.ensureBootstrapped();
          await sshService.connect();
        }
      } catch (e) {
        debugPrint('SetupService: Auto-reconnect failed: $e');
      }
    }

    // Check Termux installation first
    final isTermux = await termuxBridge.isTermuxInstalled();
    // final isConnected = true; // Mock for Flutter testing
    final isConnected = sshService.isConnected;

    bool isFlutter = false;
    bool isGit = false;
    bool isX11 = false;

    if (isConnected) {
      try {
        // 1. Verify functionality
        final gitResult =
            await sshService.executeWithDetails('git --version');
        isGit = gitResult.exitCode == 0;

        final result =
            await sshService.executeWithDetails('source /data/data/com.termux/files/usr/etc/profile.d/flutter.sh 2>/dev/null; flutter --version 2>&1');
        debugPrint(
            'TERMUX_IDE_SETUP: flutter --version -> ${result.exitCode}, val: ${result.stdout}');
        isFlutter = result.exitCode == 0 && result.stdout.contains('Flutter');

        if (isFlutter) {
          debugPrint('TERMUX_IDE_SETUP: Flutter FOUND and WORKING!');
        } else {
          debugPrint('TERMUX_IDE_SETUP: Flutter NOT found or BROKEN.');
        }
        isX11 = await x11Service.isInstalled();
      } catch (e) {
        debugPrint('TERMUX_IDE_SETUP: Error checking environment: $e');
        // Ignore errors during check
      }
    } else {
      // If SSH not connected, try checking via bridge (Intent)
      debugPrint('TERMUX_IDE_SETUP: SSH not connected. Checking via bridge...');
      // Limited check via bridge if SSH down
      isFlutter = await termuxBridge.isFlutterInstalled();
    }

    debugPrint(
        'TERMUX_IDE_SETUP: Final Check -> isFlutter: $isFlutter, isGit: $isGit, isTermux: $isTermux, isSSH: $isConnected');

    state = state.copyWith(
      isTermuxInstalled: isTermux,
      isSSHConnected: isConnected,
      isGitInstalled: isGit,
      isFlutterInstalled: isFlutter,
      isX11Installed: isX11,
      // If we found flutter, we are definitely not "installing" anymore
      isInstalling: isFlutter ? false : state.isInstalling,
    );
  }

  /// Install X11 environment (x11-repo, termux-x11-nightly, fix dependencies)
  Future<void> installX11() async {
    final sshService = ref.read(sshServiceProvider);

    // Ensure SSH is connected
    if (!sshService.isConnected) {
      state = state.copyWith(
          isInstalling: true, installLog: l10n.establishingSshConnection);
      try {
        await sshService.connect();
      } catch (e) {
        state = state.copyWith(
            installLog: l10n.sshConnectionFailedCannotContinueInstalling((state.installLog ?? ''), e));
        return;
      }
    }

    state = state.copyWith(
        isInstalling: true,
        installLog: l10n.installingTheX11GraphicalEnvironmentThis);

    try {
      // 1. Install x11-repo
      state = state.copyWith(
          installLog: l10n.enablingTheX11Repository(state.installLog ?? ""));
      await sshService.executeWithDetails('pkg install x11-repo -y');

      // 2. Fix broken dependencies (Crucial step observed in E2E)
      state = state.copyWith(
          installLog: l10n.checkingAndRepairingPackageDependenciesApt(state.installLog ?? ""));
      // We ignore exit code here as there might be nothing to fix, but we run it just in case
      await sshService.executeWithDetails('apt --fix-broken install -y');

      // 3. Install termux-x11-nightly and pulseaudio
      state = state.copyWith(
          installLog: l10n.installingTermuxX11NightlyAndPulseaudio(state.installLog ?? ""));
      final installResult = await sshService.executeWithDetails('pkg install termux-x11-nightly pulseaudio -y');

      if (installResult.exitCode != 0) {
        throw Exception(l10n.installationFailed2(installResult.stderr));
      }

      // 4. Configure environment variables in .bashrc (Persistence)
      state = state.copyWith(
          installLog: l10n.settingEnvironmentVariablesBashrc(state.installLog ?? ""));
      
      // Check if DISPLAY is already in bashrc to avoid duplicates
      final bashrcCheck = await sshService.executeWithDetails('grep -q "DISPLAY=:0" ~/.bashrc');
      if (bashrcCheck.exitCode != 0) {
          // Add variables
          await sshService.executeWithDetails('echo "export TMPDIR=\$PREFIX/tmp" >> ~/.bashrc');
          await sshService.executeWithDetails('echo "export PKG_CONFIG_PATH=\$PREFIX/lib/pkgconfig" >> ~/.bashrc');
          await sshService.executeWithDetails('echo "export DISPLAY=:0" >> ~/.bashrc');
          state = state.copyWith(
            installLog: l10n.addedDisplayAndTmpdirSettingsTo(state.installLog ?? ""),
          );
      } else {
        state = state.copyWith(
            installLog: l10n.environmentVariablesAlreadyExistSkipping(state.installLog ?? ""),
          );
      }

      state = state.copyWith(
          isInstalling: false,
          installLog: l10n.x11InstallationCompleteRememberToInstall(state.installLog ?? ""),
          isX11Installed: true,
      );

      // Refresh environment
      await checkEnvironment();

    } catch (e) {
      state = state.copyWith(
        isInstalling: false,
        installLog: l10n.x11InstallationError(state.installLog ?? "", e),
      );
    }
  }


  /// Go directly to Flutter installation step (via permission step)
  void goToFlutterStep() {
    state = state.copyWith(
      currentStep: SetupStep.termuxPermission,
      isFlutterInstalled: false,
    );
  }

  /// Move to next step
  void nextStep() {
    switch (state.currentStep) {
      case SetupStep.welcome:
        // After welcome, go to environment check
        state = state.copyWith(currentStep: SetupStep.environmentCheck);
        break;
      case SetupStep.environmentCheck:
        // Go to permissions step first to ensure external apps are allowed
        state = state.copyWith(currentStep: SetupStep.termuxPermission);
        break;
      case SetupStep.termux:
        state = state.copyWith(currentStep: SetupStep.ssh);
        break;
      case SetupStep.termuxPermission:
        state = state.copyWith(currentStep: SetupStep.dependencies);
        break;
      case SetupStep.dependencies:
        state = state.copyWith(currentStep: SetupStep.ssh);
        break;
      case SetupStep.ssh:
        // Always go to Flutter from SSH for now to simplify setup
        state = state.copyWith(currentStep: SetupStep.flutter);
        break;
      case SetupStep.flutter:
        // Assume installation done or skipped
        state = state.copyWith(currentStep: SetupStep.x11);
        break;
      case SetupStep.x11:
        state = state.copyWith(currentStep: SetupStep.complete);
        break;
      case SetupStep.complete:
        // Finish
        break;
    }
  }

  /// Retry connection
  Future<bool> retryConnection() async {
    // Force a connection attempt
    await ref.read(sshServiceProvider).connectWithRetry();
    await checkEnvironment();
    return state.isSSHConnected;
  }

  /// Install Flutter using the script (via SSH)
  Future<void> installFlutter() async {
    final sshService = ref.read(sshServiceProvider);

    // Ensure SSH is connected
    if (!sshService.isConnected) {
      state =
          state.copyWith(isInstalling: true, installLog: l10n.establishingSshConnection);
      try {
        await sshService.connect();
      } catch (e) {
        state = state.copyWith(
            installLog: l10n.sshConnectionFailedTryingToInstall((state.installLog ?? ''), e));
      }
    }

    if (!sshService.isConnected) {
      // Fall back to Bridge installation if SSH not connected
      await installFlutterViaBridge();
      return;
    }

    state = state.copyWith(
        isInstalling: true, installLog: l10n.initializingInstallerPleaseDoNotClose);

    try {
      // 1. Download the script
      state =
          state.copyWith(installLog: l10n.downloadingInstallScript(state.installLog ?? ""));

      final downloadCmd =
          '/data/data/com.termux/files/usr/bin/curl -sLf https://raw.githubusercontent.com/ImL1s/termux-flutter-wsl/master/install_flutter_complete.sh -o ~/install_termux_flutter.sh';
      final downloadResult = await sshService.executeWithDetails(downloadCmd);

      if (downloadResult.exitCode != 0) {
        throw Exception(
            l10n.downloadFailedCode(downloadResult.exitCode, downloadResult.stderr, downloadResult.stdout));
      }

      state = state.copyWith(
          installLog: l10n.downloadCompleteSettingExecutePermission(state.installLog ?? ""));

      // 2. Make it executable
      await sshService
          .executeWithDetails('chmod +x ~/install_termux_flutter.sh');

      // 2.5 Fix a possible libuuid link problem (common in Termux)
      state = state.copyWith(
          installLog: l10n.repairingDependenciesAndInstallingTermuxTools(state.installLog ?? ""));
      await sshService.executeWithDetails(
          'pkg install -y termux-tools libandroid-posix-semaphore libuuid 2>/dev/null || true');

      // 3. Run the script (in the background with nohup to avoid SSH timeouts)
      state = state.copyWith(
          installLog:
              l10n.runningInstallScriptThisMayTake(state.installLog ?? ""));

      // Run the script in the background with nohup, logging to a file
      const logFile = '/data/data/com.termux/files/home/flutter_install.log';
      const installCmd =
          'nohup /data/data/com.termux/files/usr/bin/bash ~/install_termux_flutter.sh > $logFile 2>&1 &';

      // Start the background installation
      await sshService.executeWithDetails(installCmd);

      // Wait a second for the script to start
      await Future.delayed(const Duration(seconds: 1));

      // Monitor the log file until the installation finishes
      // Monitoring loop, checks every 2 seconds
      bool installComplete = false;
      int checkCount = 0;
      const maxChecks = 300; // Wait at most 10 minutes (300 * 2 seconds)

      while (!installComplete && checkCount < maxChecks) {
        await Future.delayed(const Duration(seconds: 2));
        checkCount++;

        // Read the latest log contents
        final logResult = await sshService.executeWithDetails('cat $logFile');
        if (logResult.exitCode == 0) {
          state = state.copyWith(
            installLog:
                l10n.initializingInstallerPleaseDoNotClose2(logResult.stdout),
          );

          // Check whether the installation finished (the script prints "Installation Complete!" at the end)
          if (logResult.stdout.contains('Installation Complete!') ||
              logResult.stdout.contains('安裝完成') ||
              logResult.stdout.contains('Verify installation:')) {
            installComplete = true;
          }
        }

        // Check whether the script is still running
        final psResult = await sshService
            .executeWithDetails('pgrep -f install_termux_flutter || echo done');
        if (psResult.stdout.trim() == 'done' && checkCount > 5) {
          // The script has finished
          installComplete = true;
        }
      }

      // Verify installation result and fix shebangs
      final flutterPathResult = await sshService.executeWithDetails(
          'which flutter || (ls ~/flutter/bin/flutter 2>/dev/null && echo /data/data/com.termux/files/home/flutter/bin/flutter)');
      if (flutterPathResult.exitCode == 0 &&
          flutterPathResult.stdout.trim().isNotEmpty) {
        final flutterPath = flutterPathResult.stdout.trim();
        state = state.copyWith(
            installLog:
                l10n.fixingExecutablePathsShebangsOfFlutter(state.installLog ?? ""));

        // Fix shebangs for the main binary and everything in its bin dir
        final flutterBinDir = flutterPath.replaceAll('/flutter', '');
        await sshService.executeWithDetails(
            'termux-fix-shebang "$flutterPath" && find "$flutterBinDir" -type f -exec termux-fix-shebang {} \\; && termux-fix-shebang "\$PREFIX/opt/flutter/packages/flutter_tools/bin/tool_backend.sh"');

        state = state.copyWith(
          isInstalling: false,
          installLog: l10n.installScriptFinishedFlutterIsReady(state.installLog ?? ""),
          isFlutterInstalled: true,
        );
      } else {
        state = state.copyWith(
          isInstalling: false,
          installLog:
              l10n.installScriptFinishedButTheFlutter(state.installLog ?? ""),
          isFlutterInstalled: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isInstalling: false,
        installLog: l10n.errorDuringInstallation(state.installLog ?? "", e),
      );
    }
  }

  /// Install Flutter via Termux Bridge (no SSH required)
  Future<void> installFlutterViaBridge() async {
    final termuxBridge = ref.read(termuxBridgeProvider);

    state = state.copyWith(
      isInstalling: true,
      installLog:
          l10n.startingInstallScriptFallbackSwitchTo(state.installLog ?? ""),
    );

    try {
      await termuxBridge.installFlutter();

      // Note: We can't know when it finishes since it runs in Termux
      // User should manually check or call checkEnvironment()
      state = state.copyWith(
        installLog:
            l10n.installCommandSentToTermuxCheck(state.installLog ?? ""),
      );
    } catch (e) {
      state = state.copyWith(
        isInstalling: false,
        installLog: l10n.sendingFailed(state.installLog ?? "", e),
      );
    }
  }

  /// Set installing state (for UI control)
  void setInstalling(bool installing, {String? log}) {
    state = state.copyWith(
      isInstalling: installing,
      installLog: log ?? state.installLog,
    );
  }


  /// Install Dependencies (Git, pkg upgrade)
  Future<void> installDependencies() async {
    final sshService = ref.read(sshServiceProvider);

    // Ensure SSH is connected
    if (!sshService.isConnected) {
      state = state.copyWith(
          isInstalling: true, installLog: l10n.establishingSshConnection);
      try {
        await sshService.connect();
      } catch (e) {
        state = state.copyWith(
            installLog: l10n.sshConnectionFailedPleaseCheckThe((state.installLog ?? ''), e));
        return;
      }
    }

    state = state.copyWith(
        isInstalling: true,
        installLog: l10n.updatingSystemPackagesAndInstallingGit);

    try {
      // Use 'yes n' to answer 'No' to all interactive prompts during upgrade
      // This is crucial for automation
      // Also install curl and wget which are needed for the flutter install script
      const cmd =
          'yes n | pkg upgrade -y && pkg install git curl wget clang cmake ninja pkg-config gtk3 binutils -y && echo "DEPENDENCIES_INSTALLED"';

      state = state.copyWith(
          installLog:
              l10n.runningPkgUpgradeYPkgInstall((state.installLog ?? '')));

      final result = await sshService.executeWithDetails(cmd);

      if (result.exitCode == 0) {
        state = state.copyWith(
          isInstalling: false,
          installLog: l10n.installationSuccessfulGitIsReadyThe((state.installLog ?? '')),
          isGitInstalled: true,
        );
        // Refresh environment logic
        await checkEnvironment();
      } else {
        state = state.copyWith(
          isInstalling: false,
          installLog:
              l10n.installationFailedCode((state.installLog ?? ''), result.exitCode, result.stderr, result.stdout),
        );
      }
    } catch (e) {
      state = state.copyWith(
        isInstalling: false,
        installLog: l10n.anErrorOccurred2((state.installLog ?? ''), e),
      );
    }
  }

  /// Automate Termux permission setup (allow-external-apps)
  Future<void> setupTermuxPermissions() async {
    final sshService = ref.read(sshServiceProvider);

    state = state.copyWith(
        isInstalling: true, installLog: l10n.configuringTermuxPermissionsPleaseDoNot);

    try {
      // 1. Check/Install SSH connection first
      if (!sshService.isConnected) {
        state = state.copyWith(
            installLog: l10n.tryingToConnect((state.installLog ?? '')));
        try {
          await sshService.connect();
        } catch (e) {
          // If SSH fails, we can't automate this via SSH.
           state = state.copyWith(
            isInstalling: false,
            installLog: l10n.sshConnectionFailedCannotConfigureAutomatically((state.installLog ?? '')),
          );
          return;
        }
      }

      state = state.copyWith(
            installLog: l10n.sshConnectedWritingConfigFile((state.installLog ?? '')));

      // 2. Execute command
      // mkdir -p ~/.termux
      // echo "allow-external-apps=true" > ~/.termux/termux.properties
      // termux-reload-settings
      const cmd = 'mkdir -p ~/.termux && echo "allow-external-apps=true" > ~/.termux/termux.properties && termux-reload-settings';
      
      final result = await sshService.executeWithDetails(cmd);

      if (result.exitCode == 0) {
         state = state.copyWith(
          isInstalling: false,
          installLog: l10n.configurationSuccessfulAllowExternalAppsIs((state.installLog ?? '')),
        );
      } else {
        state = state.copyWith(
          isInstalling: false,
          installLog:
              l10n.configurationFailedCode((state.installLog ?? ''), result.exitCode, result.stderr, result.stdout),
        );
      }

    } catch (e) {
      state = state.copyWith(
        isInstalling: false,
        installLog: l10n.anErrorOccurred2((state.installLog ?? ''), e),
      );
    }
  }

  /// Verify Termux connection by running a simple command
  Future<void> verifyTermuxConnection() async {
    state = state.copyWith(isInstalling: true, installLog: l10n.verifyingTermuxConnectionPermission);
    
    try {
      final result = await ref.read(termuxBridgeProvider).executeCommand('echo "connection_ok"');
      
      if (result.exitCode == 0 && result.stdout.contains('connection_ok')) {
        state = state.copyWith(
          isInstalling: false,
          installLog: l10n.connectionVerifiedPermissionsAreSetCorrectly((state.installLog ?? '')),
        );
        // Refresh environment logic as well
        await checkEnvironment();
      } else {
        state = state.copyWith(
          isInstalling: false,
          installLog: l10n.verificationFailedMakeSureYouRan((state.installLog ?? '')),
        );
      }
    } catch (e) {
      state = state.copyWith(
        isInstalling: false,
        installLog: l10n.anErrorOccurredPermissionMayHave((state.installLog ?? '')),
      );
    }
  }
}

final setupServiceProvider =
    NotifierProvider<SetupService, SetupState>(SetupService.new);
