import 'package:flutter/material.dart';
import '../setup/setup_wizard.dart';
import '../setup/setup_service.dart';
import '../termux/termux_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// Guide dialog shown when Flutter is not installed
class FlutterMissingDialog extends ConsumerWidget {
  final String errorMessage;

  const FlutterMissingDialog({
    super.key,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Color(0xFFF9E2AF), size: 28),
          SizedBox(width: 12),
          Text(
            l10n.flutterIsNotInstalled,
            style: TextStyle(color: Color(0xFFCDD6F4), fontSize: 18),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.toCreateAFlutterProjectInstall,
            style: TextStyle(color: Color(0xFFBAC2DE), height: 1.5),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF11111B),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF313244)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline,
                    color: Color(0xFFF38BA8), size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage.length > 100
                        ? '${errorMessage.substring(0, 100)}...'
                        : errorMessage,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      color: Color(0xFFA6ADC8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.later, style: TextStyle(color: Color(0xFF6C7086))),
        ),
        TextButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            // Open Termux and show install command
            ref.read(termuxBridgeProvider).openTermux();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.runTheInstallCommandInTermux),
                duration: Duration(seconds: 5),
              ),
            );
          },
          icon: const Icon(Icons.terminal, size: 16),
          label: Text(l10n.manualInstall),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFFBAC2DE)),
        ),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            // Set state to Flutter step before navigation
            ref.read(setupServiceProvider.notifier).goToFlutterStep();
            // Navigate to Setup Wizard
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SetupWizardPage()),
            );
          },
          icon: const Icon(Icons.download, size: 16),
          label: Text(l10n.installNow),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF89B4FA),
            foregroundColor: const Color(0xFF1E1E2E),
          ),
        ),
      ],
    );
  }
}

/// Shows the Flutter-not-installed dialog
Future<void> showFlutterMissingDialog(
  BuildContext context,
  String errorMessage,
) {
  return showDialog(
    context: context,
    builder: (context) => FlutterMissingDialog(errorMessage: errorMessage),
  );
}

/// Checks whether an error message means Flutter is not installed
bool isFlutterNotFoundError(String error) {
  final lowerError = error.toLowerCase();
  return lowerError.contains('flutter: command not found') ||
      lowerError.contains('flutter: not found') ||
      lowerError.contains('no such file or directory') &&
          lowerError.contains('flutter') ||
      lowerError.contains('command not found: flutter');
}
