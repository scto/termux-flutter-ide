import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_providers.dart';
import 'shortcut_viewer.dart';
import '../theme/app_theme.dart';
import '../debug/termux_debug_page.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fontSize = ref.watch(fontSizeProvider);
    final editorTheme = ref.watch(editorThemeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Font Size Section
          _buildSectionTitle(context, l10n.fontSize),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${fontSize.toInt()} px',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: fontSize > FontSizeNotifier.minSize
                                ? () => ref
                                    .read(fontSizeProvider.notifier)
                                    .setFontSize(fontSize - 1)
                                : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: fontSize < FontSizeNotifier.maxSize
                                ? () => ref
                                    .read(fontSizeProvider.notifier)
                                    .setFontSize(fontSize + 1)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Slider(
                    value: fontSize,
                    min: FontSizeNotifier.minSize,
                    max: FontSizeNotifier.maxSize,
                    divisions:
                        (FontSizeNotifier.maxSize - FontSizeNotifier.minSize)
                            .toInt(),
                    label: '${fontSize.toInt()} px',
                    onChanged: (value) {
                      ref.read(fontSizeProvider.notifier).setFontSize(value);
                    },
                  ),
                  // Preview
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'void main() {\n  debugPrint("Hello, World!");\n}',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: fontSize,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // App Theme Section
          _buildSectionTitle(context, l10n.appTheme),
          Card(
            child: RadioGroup<AppThemeMode>(
              groupValue: ref.watch(appThemeProvider),
              onChanged: (value) {
                if (value != null) {
                  ref.read(appThemeProvider.notifier).setTheme(value);
                }
              },
              child: Column(
                children: AppThemeMode.values.map((theme) {
                  return RadioListTile<AppThemeMode>(
                    title: Text(theme.displayName),
                    value: theme,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Editor Theme Section
          _buildSectionTitle(context, l10n.editorTheme),
          Card(
            child: RadioGroup<EditorTheme>(
              groupValue: editorTheme,
              onChanged: (value) {
                if (value != null) {
                  ref.read(editorThemeProvider.notifier).setTheme(value);
                }
              },
              child: Column(
                children: EditorTheme.values.map((theme) {
                  return RadioListTile<EditorTheme>(
                    title: Text(theme.displayName),
                    value: theme,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Keyboard Shortcuts Section
          _buildSectionTitle(context, l10n.keyboardShortcuts2),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: ShortcutViewer(),
            ),
          ),
          const SizedBox(height: 24),

          // Developer Tools Section
          _buildSectionTitle(context, l10n.developerTools),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: Text(l10n.termuxDiagnostics),
              subtitle: Text(l10n.testAllTermuxInteractions),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TermuxDebugPage(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // About Section
          _buildSectionTitle(context, l10n.about),
          Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text(l10n.termuxFlutterIde),
              subtitle: Text('v0.1.0'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
