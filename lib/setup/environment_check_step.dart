import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../termux/termux_bridge.dart';
import '../termux/termux_providers.dart';
import '../termux/android_compatibility.dart';
import '../core/clipboard_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// Status of an environment check item
enum CheckStatus {
  checking,
  passed,
  failed,
  warning,
}

/// Result of a single check item
class CheckItem {
  final String title;
  final String description;
  final CheckStatus status;
  final String? fixAction;
  final VoidCallback? onFix;
  final VoidCallback? onCopy;

  const CheckItem({
    required this.title,
    required this.description,
    required this.status,
    this.fixAction,
    this.onFix,
    this.onCopy,
  });

  CheckItem copyWith({CheckStatus? status}) {
    return CheckItem(
      title: title,
      description: description,
      status: status ?? this.status,
      fixAction: fixAction,
      onFix: onFix,
      onCopy: onCopy,
    );
  }
}

/// Environment check step widget
///
/// Shows the status of all prerequisites before the Setup Wizard starts,
/// so the user sees at a glance what is missing
class EnvironmentCheckStep extends ConsumerStatefulWidget {
  final VoidCallback onAllPassed;
  final VoidCallback onContinueAnyway;

  const EnvironmentCheckStep({
    super.key,
    required this.onAllPassed,
    required this.onContinueAnyway,
  });

  @override
  ConsumerState<EnvironmentCheckStep> createState() =>
      _EnvironmentCheckStepState();
}

class _EnvironmentCheckStepState extends ConsumerState<EnvironmentCheckStep>
    with WidgetsBindingObserver {
  List<CheckItem> _checks = [];
  bool _isChecking = true;
  bool _hasLaunchedTermux = false; // Tracks whether we just came back from Termux

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _runChecks();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When the app resumes from the background after opening Termux, check again automatically
    if (state == AppLifecycleState.resumed && _hasLaunchedTermux) {
      _hasLaunchedTermux = false; // Reset the flag
      _runChecks();
    }
  }

  Future<void> _runChecks() async {
    setState(() => _isChecking = true);

    final bridge = ref.read(termuxBridgeProvider);
    final checks = <CheckItem>[];

    // 1. Termux installation check
    bool termuxInstalled = await bridge.isTermuxInstalled();
    String? installSource;

    if (termuxInstalled) {
      installSource = await bridge.getTermuxPackageInstaller();
      // "com.android.vending" is the Google Play Store
      if (installSource == 'com.android.vending') {
        checks.add(CheckItem(
          title: l10n.incompatibleTermuxVersion,
          description:
              l10n.googlePlayVersionDetectedThisVersion,
          status: CheckStatus.failed,
          fixAction: l10n.downloadLatestGithub,
          onFix: () => _openGitHubReleases(),
        ));
        termuxInstalled = false; // Treat as not installed/unusable and skip further checks
      } else {
        checks.add(CheckItem(
          title: l10n.termuxInstalled,
          description: l10n.termuxAppDetected,
          status: CheckStatus.passed,
        ));
      }
    } else {
      checks.add(CheckItem(
        title: l10n.termuxInstalled,
        description: l10n.pleaseInstallTheTermuxAppFirst,
        status: CheckStatus.failed,
        fixAction: l10n.downloadLatestGithub,
        onFix: () => _openGitHubReleases(),
      ));
    }

    // 2. RUN_COMMAND permission check (required on Android 11+)
    if (termuxInstalled) {
      final runCommandPermission = 'com.termux.permission.RUN_COMMAND';
      final hasPermission = await bridge.checkPermission(runCommandPermission);
      checks.add(CheckItem(
        title: l10n.runCommandPermission,
        description: hasPermission
            ? l10n.runCommandPermissionGranted
            : l10n.youMustGrantTheRunCommands,
        status: hasPermission ? CheckStatus.passed : CheckStatus.failed,
        fixAction: hasPermission ? null : l10n.checkAgain,
        onFix: hasPermission ? null : () => _runChecks(),
      ));

      // 3. allow-external-apps check
      final extApps = await bridge.checkExternalAppsAllowed();
      checks.add(CheckItem(
        title: 'allow-external-apps',
        description: extApps == ExternalAppsStatus.allowed
            ? l10n.externalAppsMayRunCommands
            : (hasPermission
                ? l10n.permissionDetectedButTermuxRefusesTo
                : l10n.grantTheRunCommandPermissionAbove),
        status: extApps == ExternalAppsStatus.allowed
            ? CheckStatus.passed
            : (extApps == ExternalAppsStatus.notAllowed
                ? CheckStatus.failed
                : CheckStatus.warning),
        fixAction:
            extApps == ExternalAppsStatus.allowed ? null : l10n.copyAndOpenTermux,
        onFix: extApps == ExternalAppsStatus.allowed
            ? null
            : () async {
                await ClipboardService.copyToClipboard(context,
                    'echo "allow-external-apps = true" >> ~/.termux/termux.properties && termux-reload-settings',
                    message: l10n.copiedOpeningTermux);
                _hasLaunchedTermux = true; // Remember that Termux was opened so we re-check on return
                await ref.read(termuxBridgeProvider).launchTermux();
              },
      ));
    }

    // 3. Draw over apps permission (only needed when Termux is installed)
    if (termuxInstalled) {
      final canOverlay = await bridge.canDrawOverlays();
      checks.add(CheckItem(
        title: l10n.drawOverAppsPermission,
        description: canOverlay ? l10n.overlayPermissionGranted : l10n.android10NeedsThisPermissionTo,
        status: canOverlay ? CheckStatus.passed : CheckStatus.warning,
        fixAction: canOverlay ? null : l10n.openSettings,
        onFix: canOverlay ? null : () => bridge.openTermuxSettings(),
      ));

      // 4. Termux prefix check
      try {
        final prefixOk = await bridge.checkTermuxPrefix();
        checks.add(CheckItem(
          title: l10n.termuxEnvironmentVariables,
          description: prefixOk ? l10n.prefixIsSetCorrectly : l10n.cannotAccessPrefixUsrBin,
          status: prefixOk ? CheckStatus.passed : CheckStatus.failed,
          fixAction: prefixOk ? null : l10n.fix,
          onFix: prefixOk ? null : () => _showPrefixHelp(),
        ));
      } catch (_) {
        // Ignore check errors so the screen does not hang
      }

      // 5. SSH service status
      try {
        final sshOk = await bridge.checkSSHServiceStatus();
        checks.add(CheckItem(
          title: l10n.sshServiceStatus,
          description: sshOk ? l10n.sshdIsRunningPort8022 : l10n.sshdServiceNotDetected,
          status: sshOk ? CheckStatus.passed : CheckStatus.warning,
          fixAction: sshOk ? null : l10n.start,
          // Starting tries to run setupTermuxSSH
          onFix: sshOk ? null : () => _startSSHService(bridge),
          onCopy: sshOk
              ? null
              : () => ClipboardService.copyToClipboard(
                  context, 'pkg update && pkg install -y openssh && sshd'),
        ));
      } catch (_) {}

      // 6. Battery optimization (OEM-specific check)
      final oem = AndroidCompatibilityService.detectOemVendor();
      final isKnownRestrictedOem =
          oem != OemVendor.other && oem != OemVendor.google;

      checks.add(CheckItem(
        title: isKnownRestrictedOem
            ? l10n.batteryOptimization(oem.name.toUpperCase())
            : l10n.batteryOptimizationExemption,
        description: isKnownRestrictedOem
            ? l10n.deviceDetectedTurnOffTheBattery(oem.name)
            : l10n.exemptingTermuxFromBatteryOptimizationIs,
        status:
            isKnownRestrictedOem ? CheckStatus.warning : CheckStatus.warning,
        fixAction: l10n.openSettings,
        onFix: () {
          // For specific vendors we can show a more detailed guide dialog
          if (isKnownRestrictedOem) {
            _showOemGuidance(oem, bridge);
          } else {
            bridge.openBatteryOptimizationSettings();
          }
        },
      ));
    } // end of if (termuxInstalled)

    if (!mounted) return;

    setState(() {
      _checks = checks;
      _isChecking = false;
    });

    // Check whether everything passed
    final allPassed = checks.every((c) =>
        c.status == CheckStatus.passed || c.status == CheckStatus.warning);
    final hasCriticalFail = checks.any((c) => c.status == CheckStatus.failed);

    if (allPassed && !hasCriticalFail) {
      // Short delay so the user sees the result
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 800), widget.onAllPassed);
      }
    }
  }

  void _showOemGuidance(OemVendor vendor, TermuxBridge bridge) {
    final guidance = AndroidCompatibilityService.getOemGuidance(vendor);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.setupGuide(vendor.name.toUpperCase())),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.followTheseStepsToKeepThe),
            const SizedBox(height: 8),
            Text(guidance.steps.join('\n')),
            const SizedBox(height: 16),
            Text(l10n.settingsPath(guidance.settingsPath),
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ClipboardService.copyToClipboard(
                  context, guidance.steps.join('\n'),
                  message: l10n.guideCopied);
            },
            child: Text(l10n.copyGuide),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              bridge.openBatteryOptimizationSettings();
            },
            child: Text(l10n.openBatterySettings),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.later),
          ),
        ],
      ),
    );
  }

  Future<void> _openGitHubReleases() async {
    final uri = Uri.parse('https://github.com/termux/termux-app/releases');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // Fallback to copy if launch fails
      if (!mounted) return;
      await ClipboardService.copyToClipboard(context, uri.toString(),
          message: l10n.cannotOpenTheBrowserTheGithub);
    }
  }

  void _showPrefixHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.termuxEnvironmentProblem),
        content: Text(l10n.cannotAccessPrefixUsrBin2 +
            l10n.thisMayBeBecauseTermuxIs +
            l10n.tryReinstallingTermuxOrRunningTermux),
        actions: [
          TextButton(
            onPressed: () {
              ClipboardService.copyToClipboard(context, 'termux-setup-storage',
                  message: l10n.fixCommandCopied);
            },
            child: Text(l10n.copyFixCommandTermuxSetupStorage),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _startSSHService(TermuxBridge bridge) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.tryingToStartTheSshService)),
    );
    await bridge.setupTermuxSSH();
    // Wait for startup
    if (mounted) {
      Future.delayed(const Duration(seconds: 2), _runChecks);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.checklist_rtl, size: 56, color: Color(0xFF89B4FA)),
        const SizedBox(height: 16),
        Text(
          l10n.environmentCheck,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFFCDD6F4),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.checkingTheTermuxEnvironment,
          style: TextStyle(color: Color(0xFFBAC2DE), fontSize: 14),
        ),
        const SizedBox(height: 24),

        // Check item list
        Expanded(
          child: _isChecking
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  itemCount: _checks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _buildCheckItem(_checks[index]),
                ),
        ),

        const SizedBox(height: 16),

        // Action buttons
        if (!_isChecking) ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _runChecks,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l10n.checkAgain),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFBAC2DE),
                  side: const BorderSide(color: Color(0xFF313244)),
                ),
              ),
              FilledButton.icon(
                onPressed: widget.onContinueAnyway,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(l10n.continueSetup),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF89B4FA),
                  foregroundColor: const Color(0xFF1E1E2E),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCheckItem(CheckItem item) {
    final IconData icon;
    final Color iconColor;

    switch (item.status) {
      case CheckStatus.checking:
        icon = Icons.hourglass_empty;
        iconColor = const Color(0xFF6C7086);
      case CheckStatus.passed:
        icon = Icons.check_circle;
        iconColor = const Color(0xFFA6E3A1);
      case CheckStatus.failed:
        icon = Icons.error;
        iconColor = const Color(0xFFF38BA8);
      case CheckStatus.warning:
        icon = Icons.warning_amber;
        iconColor = const Color(0xFFF9E2AF);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF313244),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: item.status == CheckStatus.failed
              ? const Color(0xFFF38BA8).withValues(alpha: 0.5)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Color(0xFFCDD6F4),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: Color(0xFFA6ADC8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (item.onCopy != null)
            IconButton(
              onPressed: item.onCopy,
              icon: const Icon(Icons.copy, size: 18, color: Color(0xFFBAC2DE)),
              tooltip: l10n.copyCommand,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          if (item.fixAction != null && item.onFix != null)
            TextButton(
              onPressed: item.onFix,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF89B4FA),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              child: Text(item.fixAction!),
            ),
        ],
      ),
    );
  }
}
