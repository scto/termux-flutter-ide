import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../settings/shortcut_viewer.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// Shows a keyboard shortcuts help dialog.
void showKeyboardShortcutsDialog(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surface,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.keyboard, size: 20, color: AppTheme.textSecondary),
                SizedBox(width: 8),
                Text(
                  l10n.keyboardShortcuts,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.surfaceVariant),
          // Shortcuts List
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              children: const [
                ShortcutViewer(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
