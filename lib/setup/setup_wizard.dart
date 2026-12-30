import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:android_intent_plus/android_intent.dart';
import '../termux/termux_providers.dart';
import '../termux/connection_diagnostics.dart';
import '../termux/ssh_service.dart';
import 'setup_service.dart';
import 'environment_check_step.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

class SetupWizardPage extends ConsumerStatefulWidget {
  const SetupWizardPage({super.key});

  @override
  ConsumerState<SetupWizardPage> createState() => _SetupWizardPageState();
}

class _SetupWizardPageState extends ConsumerState<SetupWizardPage> {
  @override
  void initState() {
    super.initState();
    debugPrint('SetupWizardPage initialized! Checking environment...');
    // Only check environment if step is still at welcome (allows goToFlutterStep to bypass)
    Future.microtask(() {
      final currentStep = ref.read(setupServiceProvider).currentStep;
      if (currentStep == SetupStep.welcome) {
        ref.read(setupServiceProvider.notifier).checkEnvironment();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(setupServiceProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E), // Catppuccin Base
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF181825), // Mantle
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF313244)), // Surface0
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildStepper(state.currentStep),
              const SizedBox(height: 32),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildStepContent(state),
                ),
              ),
              const SizedBox(height: 32),
              _buildActions(state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper(SetupStep current) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children:
            SetupStep.values.where((s) => s != SetupStep.complete).map((step) {
          final isActive = step == current;
          final isCompleted = step.index < current.index;

          return Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive || isCompleted
                      ? const Color(0xFF89B4FA)
                      : const Color(0xFF313244),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check,
                          size: 16, color: Color(0xFF1E1E2E))
                      : Text(
                          '${step.index + 1}',
                          style: TextStyle(
                            color: isActive
                                ? const Color(0xFF1E1E2E)
                                : const Color(0xFFA6ADC8),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              if (step != SetupStep.complete) // Last step before complete
                Container(
                  width: 40,
                  height: 2,
                  color: isCompleted
                      ? const Color(0xFF89B4FA)
                      : const Color(0xFF313244),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

// ... (skipping unchanged parts) ...

  Widget _buildCodeBlock(String code) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF11111B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF313244)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                code,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 14,
                  color: Color(0xFFA6E3A1),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.copy, size: 16),
            color: const Color(0xFF6C7086),
            tooltip: l10n.copy,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.copied)),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Show diagnostics dialog with error-specific guidance
  void _showDiagnosticsDialog(
      BuildContext context, ConnectionDiagnostics diag) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Row(
          children: [
            Icon(
              diag.errorType == ConnectionErrorType.authenticationFailed
                  ? Icons.lock_outline
                  : Icons.error_outline,
              color: const Color(0xFFF38BA8),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                diag.errorTitle,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                diag.explanation,
                style: const TextStyle(color: Color(0xFFBAC2DE), fontSize: 14),
              ),
              if (diag.fixCommand.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.runInTermux,
                  style: TextStyle(
                    color: Color(0xFFA6ADC8),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF11111B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF313244)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          diag.fixCommand,
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            color: Color(0xFFA6E3A1),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 16),
                        color: const Color(0xFF6C7086),
                        onPressed: () {
                          Clipboard.setData(
                              ClipboardData(text: diag.fixCommand));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(l10n.copied),
                                duration: Duration(seconds: 1)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF89B4FA).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: const Color(0xFF89B4FA).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: Color(0xFF89B4FA), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.afterwardsComeBackHereAndTap,
                        style:
                            TextStyle(color: Color(0xFF89B4FA), fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(termuxBridgeProvider).openTermux();
            },
            child: Text(l10n.openTermux),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF89B4FA),
              foregroundColor: const Color(0xFF1E1E2E),
            ),
            child: Text(l10n.gotIt),
          ),
        ],
      ),
    );
  }

  /// Builds a username preview section with edit capability
  Widget _buildUsernamePreviewSection() {
    return FutureBuilder<int?>(
      future: ref.read(termuxBridgeProvider).getTermuxUid(),
      builder: (context, snapshot) {
        String? detectedUsername;
        int? uid;

        if (snapshot.hasData && snapshot.data != null) {
          uid = snapshot.data!;
          detectedUsername = 'u0_a${uid - 10000}';
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF313244),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: detectedUsername != null
                  ? const Color(0xFFA6E3A1).withValues(alpha: 0.5)
                  : const Color(0xFFF9E2AF).withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    detectedUsername != null
                        ? Icons.person
                        : Icons.person_search,
                    color: detectedUsername != null
                        ? const Color(0xFFA6E3A1)
                        : const Color(0xFFF9E2AF),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      detectedUsername != null
                          ? l10n.detectedSshUsername
                          : l10n.cannotDetectUsernameAutomatically,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: detectedUsername != null
                            ? const Color(0xFFA6E3A1)
                            : const Color(0xFFF9E2AF),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (uid != null)
                    Text(
                      l10n.uid(uid),
                      style: const TextStyle(
                        color: Color(0xFF6C7086),
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2E),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        detectedUsername ?? l10n.pleaseEnterItManually,
                        style: TextStyle(
                          color: detectedUsername != null
                              ? Colors.white
                              : const Color(0xFF6C7086),
                          fontFamily: 'JetBrains Mono',
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () =>
                        _showUsernameEditDialog(context, detectedUsername),
                    icon: const Icon(Icons.edit, size: 14),
                    label: Text(l10n.change),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF89B4FA),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.ifTheConnectionFailsRunWhoami,
                style: TextStyle(
                  color: Color(0xFF6C7086),
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Show dialog to edit username manually
  void _showUsernameEditDialog(BuildContext context, String? currentUsername) {
    final controller = TextEditingController(text: currentUsername);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Text(l10n.setSshUsername, style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.enterTheUsernameThatWhoamiShows,
              style: TextStyle(color: Color(0xFFBAC2DE), fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(
                  color: Colors.white, fontFamily: 'JetBrains Mono'),
              decoration: InputDecoration(
                hintText: l10n.eGU0A1192,
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF313244),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final username = controller.text.trim();
              if (username.isNotEmpty) {
                await SSHService.saveUsername(username);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.usernameSaved(username))),
                  );
                  // Force rebuild
                  setState(() {});
                }
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF89B4FA),
              foregroundColor: const Color(0xFF1E1E2E),
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent(SetupState state) {
    switch (state.currentStep) {
      case SetupStep.welcome:
        return _buildWelcomeStep();
      case SetupStep.environmentCheck:
        return _buildEnvironmentCheckStep();
      case SetupStep.termux:
        return _buildTermuxStep(state);
      case SetupStep.ssh:
        return _buildSSHStep(state);
      case SetupStep.termuxPermission:
        return _buildTermuxPermissionStep();
      case SetupStep.dependencies:
        return _buildDependenciesStep(state);
      case SetupStep.flutter:
        return _buildFlutterStep(state);
      case SetupStep.x11:
        return _buildX11Step(state);
      case SetupStep.complete:
        return _buildCompleteStep();
    }
  }

  Widget _buildTermuxPermissionStep() {
    return Consumer(
      builder: (context, ref, child) {
        final state = ref.watch(setupServiceProvider);
        
        if (state.isInstalling && state.currentStep == SetupStep.termuxPermission) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Color(0xFF89B4FA)),
              const SizedBox(height: 24),
              Text(
                l10n.settingUpPermissions,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFCDD6F4),
                ),
              ),
              const SizedBox(height: 16),
              _buildLogWindow(state.installLog ?? ''),
            ],
          );
        }

        const command =
            'echo "allow-external-apps = true" >> ~/.termux/termux.properties && termux-reload-settings';

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.security, size: 64, color: Color(0xFFF9E2AF)),
          const SizedBox(height: 24),
          Text(
            l10n.allowExternalApps,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFCDD6F4),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.soTheIdeCanRunCommands,
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFBAC2DE), height: 1.5),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF11111B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF313244)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.runTheFollowingCommandInTermux,
                  style: TextStyle(color: Color(0xFFBAC2DE), fontSize: 13),
                ),
                const SizedBox(height: 12),
                _buildCodeBlock(command),
                const SizedBox(height: 16),
                Text(
                  l10n.tipThisPermissionCanOnlyBe,
                  style: TextStyle(
                    color: Color(0xFFF9E2AF),
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Test Connection Button
          ElevatedButton.icon(
            onPressed: () => ref.read(setupServiceProvider.notifier).verifyTermuxConnection(),
            icon: const Icon(Icons.wifi_tethering),
            label: Text(l10n.testConnectionTapWhenDone),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF9E2AF),
              foregroundColor: const Color(0xFF1E1E2E),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: command));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.commandCopiedToClipboard)),
              );
              ref.read(termuxBridgeProvider).openTermux();
            },
            icon: const Icon(Icons.terminal, size: 20),
            label: Text(l10n.copyCommandAndOpenTermux),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF89B4FA),
              foregroundColor: const Color(0xFF1E1E2E),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => ref.read(setupServiceProvider.notifier).nextStep(),
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: Text(l10n.iMDoneContinue),
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFFBAC2DE)),
          ),
        ],
      ),
    );
      },
    );
  }


  Widget _buildLogWindow(String log) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF11111B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF313244)),
      ),
      height: 120,
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 500),
      child: SingleChildScrollView(
        reverse: true,
        child: Text(
          log,
          style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: Color(0xFFA6ADC8)),
        ),
      ),
    );
  }

  Widget _buildDependenciesStep(SetupState state) {
    if (state.isInstalling) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF89B4FA)),
          const SizedBox(height: 24),
          Text(
            l10n.repairingEnvironmentAndInstallingDependencies,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFCDD6F4),
            ),
          ),
          const SizedBox(height: 16),
          _buildLogWindow(state.installLog ?? ''),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.build_circle, size: 64, color: Color(0xFFA6E3A1)),
          const SizedBox(height: 24),
          Text(
            l10n.dependencyCheck,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFCDD6F4),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.toMakeSureTheIdeWorks,
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFBAC2DE), height: 1.5),
          ),
          const SizedBox(height: 32),
          if (state.isGitInstalled) ...[
             Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFA6E3A1)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                   Icon(Icons.check_circle, color: Color(0xFFA6E3A1)),
                   SizedBox(width: 12),
                   Text(
                    l10n.gitIsInstalledAndTheEnvironment,
                    style: TextStyle(color: Color(0xFFA6E3A1), fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => ref.read(setupServiceProvider.notifier).nextStep(),
              icon: const Icon(Icons.arrow_forward),
              label: Text(l10n.nextStep),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF89B4FA),
                foregroundColor: const Color(0xFF1E1E2E),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
            ),
          ] else ...[
             Text(
              l10n.gitIsMissingOrDependenciesAre,
              style: TextStyle(color: Color(0xFFF38BA8), fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.read(setupServiceProvider.notifier).installDependencies(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFA6E3A1),
                foregroundColor: const Color(0xFF1E1E2E),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              icon: const Icon(Icons.auto_fix_high),
              label: Text(l10n.fixEnvironmentWithOneTapRecommended),
            ),
             const SizedBox(height: 16),
             TextButton(
              onPressed: () => ref.read(setupServiceProvider.notifier).nextStep(),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF6C7086)),
              child: Text(l10n.skipNotRecommended),
            ),
          ],
        ],
      ),
    );
  }

  /// Build the environment check step
  Widget _buildEnvironmentCheckStep() {
    return EnvironmentCheckStep(
      onAllPassed: () {
        // All checks passed, proceed to next step
        ref.read(setupServiceProvider.notifier).nextStep();
      },
      onContinueAnyway: () {
        // User wants to continue despite warnings
        ref.read(setupServiceProvider.notifier).nextStep();
      },
    );
  }

  Widget _buildTermuxStep(SetupState state) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.android, size: 64, color: Color(0xFFF9E2AF)),
        const SizedBox(height: 24),
        Text(
          l10n.termuxNotDetected,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFFCDD6F4),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.thisAppNeedsTheTermuxEnvironment,
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFBAC2DE)),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () => launchUrl(
              Uri.parse('https://f-droid.org/en/packages/com.termux/')),
          icon: const Icon(Icons.download),
          label: Text(l10n.downloadFromFDroid),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF89B4FA),
            foregroundColor: const Color(0xFF1E1E2E),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => ref.read(setupServiceProvider.notifier).nextStep(),
          child: Text(l10n.iHaveInstalledItContinue),
        ),
      ],
    );
  }

  Widget _buildX11Step(SetupState state) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.desktop_windows, size: 64, color: Color(0xFFCBA6F7)),
          const SizedBox(height: 24),
          Text(
            l10n.graphicalInterfaceX11Setup,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFCDD6F4),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.toDisplayTheScreensOfFlutter,
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFBAC2DE), height: 1.5),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF313244)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  l10n.n1RequiredPackages,
                  l10n.runInTermux,
                ),
                const SizedBox(height: 8),
                _buildCodeBlock(
                    'pkg install x11-repo && pkg install termux-x11-nightly pulseaudio -y'),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: state.isInstalling
                        ? null
                        : () {
                            ref
                                .read(setupServiceProvider.notifier)
                                .installX11();
                          },
                    icon: state.isInstalling 
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.auto_fix_high, size: 18),
                    label: Text(l10n.installX11WithOneTapAuto),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFCBA6F7),
                      foregroundColor: const Color(0xFF1E1E2E),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildSection(
                  l10n.n2InstallTheTermuxX11App,
                  l10n.downloadAndInstallTheCompanionAndroid,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => launchUrl(
                      Uri.parse(
                          'https://github.com/termux/termux-x11/releases'),
                      mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.download),
                  label: Text(l10n.downloadFromGithub),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF89B4FA),
                    foregroundColor: const Color(0xFF1E1E2E),
                  ),
                ),
                if (state.isInstalling) ...[
                  const SizedBox(height: 24),
                  const LinearProgressIndicator(color: Color(0xFFCBA6F7)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11111B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF313244)),
                    ),
                    height: 100,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      reverse: true,
                      child: Text(
                        state.installLog ?? '',
                        style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            color: Color(0xFFA6ADC8)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 32),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: state.isInstalling 
                  ? null 
                  : () => ref.read(setupServiceProvider.notifier).nextStep(),
                child: Text(l10n.skipCommandLineOnly),
              ),
              FilledButton.icon(
                onPressed: state.isInstalling
                  ? null
                  : () => ref.read(setupServiceProvider.notifier).nextStep(),
                icon: const Icon(Icons.check),
                label: Text(l10n.iMDoneNext),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFA6E3A1),
                  foregroundColor: const Color(0xFF1E1E2E),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFFBAC2DE),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.rocket_launch, size: 64, color: Color(0xFF89B4FA)),
        const SizedBox(height: 24),
        Text(
          l10n.welcomeToTermuxFlutterIde,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFFCDD6F4),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.thisWizardHelpsYouSetUp,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFFBAC2DE),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSSHStep(SetupState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            state.isSSHConnected ? Icons.link : Icons.link_off,
            size: 56,
            color: state.isSSHConnected
                ? const Color(0xFFA6E3A1)
                : const Color(0xFFF9E2AF),
          ),
          const SizedBox(height: 16),
          Text(
            state.isSSHConnected ? l10n.sshConnected2 : l10n.notConnectedToTermuxYet,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFFCDD6F4),
            ),
          ),
          const SizedBox(height: 24),
          if (!state.isSSHConnected) ...[
            // Main Action Area
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF313244)),
              ),
              child: Column(
                children: [
                  Text(
                    l10n.n1RunTheCommandInTermux,
                    style: TextStyle(
                        color: Color(0xFFBAC2DE), fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  _buildCodeBlock('pkg install openssh -y && passwd && sshd'),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noteIfYouSetItUp,
                    style: TextStyle(
                        color: Color(0xFFF38BA8),
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Username Preview/Edit Section
                  _buildUsernamePreviewSection(),

                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: state.isInstalling
                        ? null
                        : () async {
                            final proceed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(l10n.startAutomaticSetup),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.theIdeWillTryToSet),
                                    SizedBox(height: 12),
                                    Text(l10n.watchTheNotificationBarAndAllow,
                                        style: TextStyle(fontSize: 12)),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(l10n.cancel),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text(l10n.startSetup),
                                  ),
                                ],
                              ),
                            );

                            if (proceed != true) return;

                            ref
                                .read(setupServiceProvider.notifier)
                                .setInstalling(true);

                            // Step 1: Send setup command (fire-and-forget)
                            await ref
                                .read(termuxBridgeProvider)
                                .setupTermuxSSH();

                            // Step 2: Wait for sshd to start
                            await Future.delayed(const Duration(seconds: 4));

                            // Step 3: VERIFY by actually trying SSH connection
                            final sshService = ref.read(sshServiceProvider);
                            try {
                              await sshService.connect();

                              // Step 4: Generate and deploy SSH keys for future connections
                              try {
                                final keyManager = sshService.keyManager;
                                if (!await keyManager.hasKeys()) {
                                  // Generate keys in Termux and retrieve them
                                  final keyGenCmd =
                                      keyManager.getKeyGenerationCommand();
                                  final output =
                                      await sshService.execute(keyGenCmd);

                                  // Parse and store the keys
                                  final stored = await keyManager
                                      .parseAndStoreKeys(output);
                                  if (stored) {
                                    debugPrint(
                                        'SetupWizard: SSH keys generated and stored successfully');
                                  } else {
                                    debugPrint(
                                        'SetupWizard: Key generation output parsing failed, password auth will be used');
                                  }
                                }
                              } catch (keyError) {
                                debugPrint(
                                    'SetupWizard: Key generation failed: $keyError, password auth will be used');
                              }

                              // SUCCESS!
                              ref
                                  .read(setupServiceProvider.notifier)
                                  .setInstalling(false);
                              await ref
                                  .read(setupServiceProvider.notifier)
                                  .checkEnvironment();

                              if (!mounted) return;
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: const Color(0xFF1E1E2E),
                                  title: Row(
                                    children: [
                                      Icon(Icons.check_circle,
                                          color: Color(0xFFA6E3A1)),
                                      SizedBox(width: 12),
                                      Text(l10n.connected2,
                                          style:
                                              TextStyle(color: Colors.white)),
                                    ],
                                  ),
                                  content: Text(
                                    l10n.theSshEnvironmentIsSetUp,
                                    style:
                                        TextStyle(color: Color(0xFFBAC2DE)),
                                  ),
                                  actions: [
                                    FilledButton(
                                      onPressed: () => Navigator.pop(context),
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFA6E3A1),
                                        foregroundColor:
                                            const Color(0xFF1E1E2E),
                                      ),
                                      child: Text(l10n.great),
                                    ),
                                  ],
                                ),
                              );
                            } catch (e) {
                              // FAILED - show diagnostics
                              ref
                                  .read(setupServiceProvider.notifier)
                                  .setInstalling(false);

                              final diagService = ConnectionDiagnosticsService(
                                  ref.read(termuxBridgeProvider));
                              final diag = diagService.fromError(e);

                              if (!mounted) return;
                              _showDiagnosticsDialog(context, diag);
                            }
                          },
                    icon: state.isInstalling
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Color(0xFF1E1E2E)))
                        : const Icon(Icons.build_circle, size: 20),
                    label:
                        Text(state.isInstalling ? l10n.settingUp : l10n.n2TryAutomaticSshSetup),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF89B4FA),
                      foregroundColor: const Color(0xFF1E1E2E),
                      minimumSize: const Size(double.infinity, 48),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Secondary Actions (Troubleshooting)
            Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: Material(
                color: Colors.transparent,
                child: ExpansionTile(
                title: Text(
                  l10n.havingTroublePermissionsAndPassword,
                  style: TextStyle(
                    color: Color(0xFF6C7086),
                    fontSize: 14,
                  ),
                ),
                iconColor: const Color(0xFF6C7086),
                collapsedIconColor: const Color(0xFF6C7086),
                children: [
                  const SizedBox(height: 8),
                  Text(
                    l10n.ifAutomaticSshSetupDoesNothing,
                    style: TextStyle(
                        color: Color(0xFFBAC2DE), fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.makeSureYouRanTheCommand,
                    style: TextStyle(color: Color(0xFFA6ADC8), fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.ifYouSeeADisplayOver,
                    style: TextStyle(color: Color(0xFF7F849C), fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      const termuxPackage = 'com.termux';
                      final intent = AndroidIntent(
                        action:
                            'android.settings.action.MANAGE_OVERLAY_PERMISSION',
                        package: termuxPackage,
                        data: 'package:$termuxPackage',
                      );
                      await intent.launch();
                    },
                    icon: const Icon(Icons.layers_outlined, size: 18),
                    label: Text(l10n.grantOverlayPermission),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFBAC2DE),
                      side: const BorderSide(color: Color(0xFF45475A)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.manualSetupReminder,
                    style: TextStyle(
                        color: Color(0xFFBAC2DE), fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.ifAutomaticSetupFailsRunPasswd,
                    style: TextStyle(color: Color(0xFFA6ADC8), fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          ],
        ],
      ),
    );
  }

  Widget _buildFlutterStep(SetupState state) {
    if (state.isFlutterInstalled) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, size: 64, color: Color(0xFFA6E3A1)),
          const SizedBox(height: 24),
          Text(
            l10n.flutterInstalled,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFCDD6F4),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.yourDevelopmentEnvironmentIsReady,
            style: TextStyle(color: Color(0xFFBAC2DE)),
          ),
        ],
      );
    }

    if (state.isInstalling) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF89B4FA)),
          const SizedBox(height: 24),
          Text(
            l10n.installingFlutter,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFCDD6F4),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.installationMayTake1020Minutes,
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFBAC2DE), height: 1.5),
          ),
          const SizedBox(height: 16),
          if (state.installLog != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF11111B),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF313244)),
              ),
              height: 120,
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 500),
              child: SingleChildScrollView(
                reverse: true,
                child: Text(
                  state.installLog!,
                  style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      color: Color(0xFFA6ADC8)),
                ),
              ),
            ),
          const SizedBox(height: 24),
          // Add a button to manually trigger check, especially useful for Bridge flow
          OutlinedButton.icon(
            onPressed: () =>
                ref.read(setupServiceProvider.notifier).checkEnvironment(),
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(l10n.iFinishedInstallingInTermuxCheck),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF89B4FA),
              side: const BorderSide(color: Color(0xFF89B4FA)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      );
    }

    // Not installed yet - show install options
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (state.installLog != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF11111B),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: const Color(0xFFF38BA8)), // Red border for error
              ),
              height: 100,
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 500),
              child: SingleChildScrollView(
                reverse: true,
                child: Text(
                  state.installLog!,
                  style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      color: Color(0xFFF38BA8)), // Red text
                ),
              ),
            ),
          const Icon(Icons.flutter_dash, size: 64, color: Color(0xFF89B4FA)),
          const SizedBox(height: 24),
          Text(
            l10n.installFlutterSdk,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFCDD6F4),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.tapTheButtonBelowToInstall,
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFBAC2DE), height: 1.5),
          ),
          const SizedBox(height: 32),

          // Primary action - Install Flutter
          ElevatedButton.icon(
            onPressed: () {
              // Use SetupService method to install Flutter
              ref.read(setupServiceProvider.notifier).installFlutter();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.installationStartedCheckTheTermuxApp),
                  duration: Duration(seconds: 5),
                ),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 20),
            label: Text(l10n.installFlutterWithOneTap, style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF89B4FA),
              foregroundColor: const Color(0xFF1E1E2E),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Secondary actions
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: () =>
                    ref.read(setupServiceProvider.notifier).checkEnvironment(),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l10n.checkAgain),
                style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFBAC2DE)),
              ),
              TextButton.icon(
                onPressed: () =>
                    ref.read(setupServiceProvider.notifier).nextStep(),
                icon: const Icon(Icons.skip_next, size: 18),
                label: Text(l10n.alreadyInstalledSkip),
                style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFBAC2DE)),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Manual install instructions (collapsed by default)
          Material(
            color: Colors.transparent,
            child: ExpansionTile(
            title: Text(
              l10n.advancedManualInstallation,
              style: TextStyle(color: Color(0xFF6C7086), fontSize: 14),
            ),
            iconColor: const Color(0xFF6C7086),
            collapsedIconColor: const Color(0xFF6C7086),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF11111B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF313244)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.runTheFollowingCommandsInTermux,
                      style: TextStyle(color: Color(0xFFBAC2DE), fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    _buildCodeBlock(
                      'curl -sL https://raw.githubusercontent.com/ImL1s/termux-flutter-wsl/master/install_termux_flutter.sh | bash',
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () {
                        ref.read(termuxBridgeProvider).openTermux();
                      },
                      icon: const Icon(Icons.terminal, size: 16),
                      label: Text(l10n.openTermux),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF89B4FA),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildCompleteStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.celebration, size: 64, color: Color(0xFFA6E3A1)),
        const SizedBox(height: 24),
        Text(
          l10n.setupComplete,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFFCDD6F4),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.youCanNowStartDevelopingApps,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFFBAC2DE),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(SetupState state) {
    if (state.currentStep == SetupStep.welcome) {
      return ElevatedButton(
        onPressed: () => ref.read(setupServiceProvider.notifier).nextStep(),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF89B4FA),
          foregroundColor: const Color(0xFF1E1E2E),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        ),
        child: Text(l10n.startSetup),
      );
    }

    if (state.currentStep == SetupStep.termuxPermission) {
      return ElevatedButton(
        onPressed: () => ref.read(setupServiceProvider.notifier).nextStep(),
        child: Text(l10n.iVeEnabledItNext),
      );
    }

    if (state.currentStep == SetupStep.ssh) {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed: () =>
                ref.read(setupServiceProvider.notifier).retryConnection(),
            child: Text(l10n.retryConnection2),
          ),
          if (state.isSSHConnected)
            ElevatedButton(
              onPressed: () =>
                  ref.read(setupServiceProvider.notifier).nextStep(),
              child: Text(l10n.next2),
            )
          else
            TextButton(
              onPressed: () =>
                  ref.read(setupServiceProvider.notifier).nextStep(),
              child: Text(l10n.skipUseBridge),
            ),
        ],
      );
    }

    if (state.currentStep == SetupStep.flutter) {
      if (state.isFlutterInstalled) {
        return ElevatedButton(
          onPressed: () => ref.read(setupServiceProvider.notifier).nextStep(),
          child: Text(l10n.next2),
        );
      }
      return const SizedBox
          .shrink(); // Action is inside content (install button)
    }

    if (state.currentStep == SetupStep.complete) {
      return ElevatedButton(
        onPressed: () {
          // Close wizard
          Navigator.of(context).pop();
          // In a real app routing, we might configure GoRouter to redirect
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFA6E3A1),
          foregroundColor: const Color(0xFF1E1E2E),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        ),
        child: Text(l10n.startCoding),
      );
    }

    return const SizedBox.shrink();
  }
}
