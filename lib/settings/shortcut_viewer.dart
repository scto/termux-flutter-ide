import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

class ShortcutItem {
  final String keys;
  final String description;
  final String category;

  const ShortcutItem({
    required this.keys,
    required this.description,
    required this.category,
  });
}

class ShortcutViewer extends StatefulWidget {
  const ShortcutViewer({super.key});

  static final List<ShortcutItem> allShortcuts = [
    // File
    ShortcutItem(keys: 'Ctrl + S', description: l10n.saveFile2, category: l10n.file),
    ShortcutItem(keys: 'Ctrl + P', description: l10n.quickOpenFile, category: l10n.file),
    ShortcutItem(keys: 'Ctrl + W', description: l10n.closeTab, category: l10n.file),
    ShortcutItem(keys: 'Ctrl + `', description: l10n.newTerminal, category: l10n.file),

    // Edit
    ShortcutItem(keys: 'Ctrl + F', description: l10n.find, category: l10n.edit),
    ShortcutItem(keys: 'Ctrl + Shift + F', description: l10n.searchProject, category: l10n.edit),
    ShortcutItem(keys: 'Ctrl + H', description: l10n.findAndReplace, category: l10n.edit),
    ShortcutItem(keys: 'Ctrl + Z', description: l10n.undo, category: l10n.edit),
    ShortcutItem(
        keys: 'Ctrl + Y / Ctrl + Shift + Z',
        description: l10n.redo,
        category: l10n.edit),
    ShortcutItem(keys: 'Alt + Shift + F', description: l10n.formatDocument2, category: l10n.edit),

    // Navigation
    ShortcutItem(
        keys: 'Ctrl + Shift + P', description: l10n.commandPalette2, category: l10n.navigation),
    ShortcutItem(keys: 'Ctrl + B', description: l10n.toggleSidebar, category: l10n.navigation),
    ShortcutItem(keys: 'F12', description: l10n.goToDefinition2, category: l10n.navigation),
    ShortcutItem(keys: 'Shift + F12', description: l10n.findReferences2, category: l10n.navigation),

    // Debug & build
    ShortcutItem(
        keys: 'Ctrl + R / F5', description: l10n.runProject2, category: l10n.debugBuild),
    ShortcutItem(
        keys: 'Ctrl + Shift + B', description: l10n.buildApk, category: l10n.debugBuild),
    ShortcutItem(keys: 'F9', description: l10n.toggleBreakpoint, category: l10n.debugBuild),
    ShortcutItem(keys: 'Escape', description: l10n.cancelClose, category: l10n.debugBuild),
  ];

  @override
  State<ShortcutViewer> createState() => _ShortcutViewerState();
}

class _ShortcutViewerState extends State<ShortcutViewer> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = [l10n.file, l10n.edit, l10n.navigation, l10n.debugBuild];
    final query = _searchQuery.trim().toLowerCase();

    final filtered = ShortcutViewer.allShortcuts.where((item) {
      if (query.isEmpty) return true;
      return item.keys.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Filter TextField
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: l10n.searchShortcuts,
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppTheme.textDisabled,
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 18,
                color: AppTheme.textSecondary,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        size: 18,
                        color: AppTheme.textSecondary,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppTheme.background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppTheme.primary,
                  width: 1,
                ),
              ),
            ),
          ),
        ),

        // Filtered Categories List
        if (filtered.isEmpty)
          Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: Text(
                l10n.noMatchingShortcutsFound,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          )
        else
          ...categories.map((category) {
            final categoryItems =
                filtered.where((item) => item.category == category).toList();
            if (categoryItems.isEmpty) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...categoryItems.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.background,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppTheme.surfaceVariant,
                                ),
                              ),
                              child: Text(
                                item.keys,
                                style: const TextStyle(
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 11,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.description,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            );
          }),
      ],
    );
  }
}
