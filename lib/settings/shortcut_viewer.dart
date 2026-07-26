import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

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

  static const List<ShortcutItem> allShortcuts = [
    // 檔案
    ShortcutItem(keys: 'Ctrl + S', description: '儲存檔案', category: '檔案'),
    ShortcutItem(keys: 'Ctrl + P', description: '快速開啟檔案', category: '檔案'),
    ShortcutItem(keys: 'Ctrl + W', description: '關閉分頁', category: '檔案'),
    ShortcutItem(keys: 'Ctrl + `', description: '新建終端', category: '檔案'),

    // 編輯
    ShortcutItem(keys: 'Ctrl + F', description: '搜尋', category: '編輯'),
    ShortcutItem(keys: 'Ctrl + Shift + F', description: '專案搜尋', category: '編輯'),
    ShortcutItem(keys: 'Ctrl + H', description: '搜尋與取代', category: '編輯'),
    ShortcutItem(keys: 'Ctrl + Z', description: '復原', category: '編輯'),
    ShortcutItem(
        keys: 'Ctrl + Y / Ctrl + Shift + Z',
        description: '重做',
        category: '編輯'),
    ShortcutItem(keys: 'Alt + Shift + F', description: '格式化文件', category: '編輯'),

    // 導航
    ShortcutItem(
        keys: 'Ctrl + Shift + P', description: '指令面板', category: '導航'),
    ShortcutItem(keys: 'Ctrl + B', description: '切換側邊欄', category: '導航'),
    ShortcutItem(keys: 'F12', description: '跳至定義', category: '導航'),
    ShortcutItem(keys: 'Shift + F12', description: '尋找參照', category: '導航'),

    // 除錯與建置
    ShortcutItem(
        keys: 'Ctrl + R / F5', description: '執行專案', category: '除錯與建置'),
    ShortcutItem(
        keys: 'Ctrl + Shift + B', description: '建置 APK', category: '除錯與建置'),
    ShortcutItem(keys: 'F9', description: '切換中斷點', category: '除錯與建置'),
    ShortcutItem(keys: 'Escape', description: '取消 / 關閉', category: '除錯與建置'),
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
    final categories = ['檔案', '編輯', '導航', '除錯與建置'];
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
              hintText: '搜尋快捷鍵...',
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
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: Text(
                '沒有找到符合的快捷鍵',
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
