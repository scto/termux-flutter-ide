import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/termux/termux_providers.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// Dialog shown when SSH authentication fails
/// Provides user with clear instructions to fix the issue
class SSHErrorDialog extends ConsumerWidget {
  final VoidCallback onRetry;
  final String errorMessage;

  const SSHErrorDialog({
    super.key,
    required this.onRetry,
    required this.errorMessage,
  });

  static const String _fixCommand =
      'echo "allow-external-apps=true" >> ~/.termux/termux.properties && '
      'termux-reload-settings && '
      'pkg install -y openssh && '
      'echo -e "termux\\ntermux" | passwd && '
      'sshd';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine error type
    final isAuthError =
        errorMessage.contains('SSHAuthFailError') ||
        errorMessage.contains('authentication');
    final isConnectionRefused = errorMessage.contains('Connection refused');
    final isNetworkError =
        errorMessage.contains('Network is unreachable') ||
        errorMessage.contains('No route to host');

    String titleText = l10n.sshConnectionFailed2;
    String explanation = l10n.anUnknownConnectionErrorOccurredPlease;
    List<Widget> steps = [];

    // --- CASE 1: Authentication Error ---
    if (isAuthError) {
      titleText = l10n.authenticationFailed;
      explanation = l10n.termuxMayNotBeFullyConfigured;
      steps = [
        // Auto Fix Option
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF313244),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFA6E3A1).withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_fix_high, color: Color(0xFFA6E3A1), size: 20),
                  SizedBox(width: 8),
                  Text(
                    l10n.recommendedFixConfigurationAutomatically,
                    style: TextStyle(
                      color: Color(0xFFA6E3A1),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.theIdeWillAutomaticallyTryTo,
                style:
                    TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    // Show processing snackbar
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.fixingSshConfigurationWatchForTermux),
                        duration: Duration(seconds: 2),
                      ),
                    );

                    // Run comprehensive setup
                    await ref.read(termuxBridgeProvider).setupTermuxSSH();

                    // Trigger retry after short delay
                    Future.delayed(const Duration(seconds: 3), onRetry);
                  },
                  icon: const Icon(Icons.build_circle, size: 18),
                  label: Text(l10n.runAutoFix),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFA6E3A1),
                    foregroundColor: const Color(0xFF1E1E2E),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        Text(l10n.orTroubleshootManually,
            style: TextStyle(color: Colors.white54, fontSize: 12)),

        // Manual Steps (Collapsed/Simplified)
        _buildStep(
          number: '1',
          title: l10n.checkUsername,
          description: l10n.runWhoamiInTermuxIfIt,
        ),
        // Username input section
        _buildUsernameInputSection(context, ref),
      ];
    }
    // --- CASE 2: Connection Refused (SSHD not running) ---
    else if (isConnectionRefused) {
      titleText = l10n.connectionRefused;
      explanation = l10n.theTermuxSshServiceSshdMay;
      steps = [
        _buildStep(
          number: '1',
          title: l10n.openTermux,
          description: l10n.tapTheButtonBelowToOpen,
        ),
        _buildStep(
          number: '2',
          title: l10n.startSshd,
          description: l10n.typeTheSshdCommandAndPress,
        ),
        _buildStep(
          number: '3',
          title: l10n.checkTheService,
          description: l10n.ifTheCommandIsNotFound,
        ),
      ];
    }
    // --- CASE 3: Network Error (Process not running/dozing) ---
    else if (isNetworkError) {
      titleText = l10n.networkUnreachable;
      explanation = l10n.cannotConnectToTermuxMakeSure;
      steps = [
        _buildStep(
          number: '1',
          title: l10n.openTermux,
          description: l10n.tapTheButtonBelowAndMake,
        ),
        _buildStep(
          number: '2',
          title: l10n.preventSleep,
          description: l10n.tapAcquireWakelockInTheTermux,
        ),
      ];
    }
    // --- CASE 4: Default / Complex Error ---
    else {
      explanation = l10n.ifThisIsYourFirstTime;
      steps = [
        _buildStep(
          number: '1',
          title: l10n.openTermux,
          description: l10n.tapTheButtonBelowToOpen,
        ),
        _buildStep(
          number: '2',
          title: l10n.runTheFullRepairCommand,
          description: l10n.copyAndPasteTheFollowingCommand,
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black38,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: SelectableText(
                  _fixCommand,
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 18),
                color: Colors.white54,
                onPressed: () {
                  Clipboard.setData(const ClipboardData(text: _fixCommand));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.commandCopied),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                tooltip: l10n.copyCommand,
              ),
            ],
          ),
        ),
      ];
    }

    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E2E),
      title: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[400], size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              titleText,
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
            // Error message box
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withAlpha(76)),
              ),
              child: SelectableText(
                errorMessage,
                style: TextStyle(
                  color: Colors.red[300],
                  fontSize: 12,
                  fontFamily: 'monospace',
                ),
              ),
            ),

            // Explanation
            Text(
              explanation,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 16),

            // Steps
            ...steps.expand((step) => [step, const SizedBox(height: 12)]),

            const SizedBox(height: 8),
          ],
        ),
      ),
      actions: [
        // Open Termux Button
        OutlinedButton.icon(
          onPressed: () {
            ref.read(termuxBridgeProvider).openTermux();
          },
          icon: const Icon(Icons.terminal),
          label: Text(l10n.openTermux),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white24),
          ),
        ),
        const SizedBox(width: 8),

        // Settings Button (Optional)
        OutlinedButton.icon(
          onPressed: () {
            ref.read(termuxBridgeProvider).openTermux();
          },
          icon: const Icon(Icons.settings),
          label: Text(l10n.permissionSetup),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white24),
          ),
        ),
        const SizedBox(width: 8),

        // Retry Button
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            onRetry();
          },
          icon: const Icon(Icons.refresh),
          label: Text(l10n.retryConnection2),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildStep({
    required String number,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Colors.blueAccent,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds a username input section for manual override
  Widget _buildUsernameInputSection(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF313244),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF89B4FA).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, color: Color(0xFF89B4FA), size: 18),
              SizedBox(width: 8),
              Text(
                l10n.enterUsernameManuallyOptional,
                style: TextStyle(
                  color: Color(0xFF89B4FA),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: l10n.eGU0A1192,
                    hintStyle: const TextStyle(color: Colors.white38),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    filled: true,
                    fillColor: const Color(0xFF1E1E2E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () async {
                  final username = controller.text.trim();
                  if (username.isNotEmpty) {
                    await SSHService.saveUsername(username);
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.usernameSavedRetryingConnection(username))),
                      );
                      onRetry();
                    }
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF89B4FA),
                  foregroundColor: const Color(0xFF1E1E2E),
                ),
                child: Text(l10n.saveAndRetry),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
