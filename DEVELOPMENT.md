# 開發指南

## 專案結構

```
termux-flutter-ide/
├── lib/
│   ├── main.dart              # 應用入口
│   ├── theme/
│   │   └── app_theme.dart     # 主題配置
│   ├── core/
│   │   └── providers.dart     # Riverpod Notifiers
│   ├── editor/
│   │   ├── editor_page.dart   # 主編輯器頁面
│   │   ├── code_editor_widget.dart
│   │   └── file_tabs_widget.dart
│   ├── file_manager/
│   │   └── file_tree_widget.dart
│   ├── terminal/
│   │   └── terminal_widget.dart
│   └── analyzer/              # Dart 分析器 & LSP 整合
│       └── ...
├── pubspec.yaml
└── .fvm/                      # FVM 配置
```

---

## 可用資源

### 程式碼編輯器選項

| 方案 | 說明 | 連結 |
|------|------|------|
| flutter_code_editor | ✅ 採用 - 100+ 語言支援 | [GitHub](https://github.com/akvelon/flutter-code-editor) |
| Re-Editor | 輕量級替代方案 | [pub.dev](https://pub.dev/packages/re_editor) |
| Monaco (WebView) | VS Code 核心 | 需 WebView 整合 |

### Termux 整合方案

1. **Intent 通訊** - 與 Termux 互傳指令
2. **Plugin 機制** - 深度整合
3. **Socket IPC** - 本地通訊

### Dart 分析器整合

```dart
// 使用 dart analysis_server --lsp
```

---

## 開發與功能進度 (Completed)

### 高優先級
- [x] Termux Intent 通訊實作 (`TermuxBridge` & Intent IPC)
- [x] 真實檔案系統讀寫 (`FileSystemService`)
- [x] flutter run 整合 (`FlutterRunner` & SSH 串流)

### 中優先級
- [x] Dart Analysis Server 整合 (`LspService`, Diagnostics, Hover, Definition)
- [x] 自動完成增強 (`LspCompletionItem`, Editor Gutter Markers)
- [x] 搜尋功能 (全專案/檔案內搜尋, 替換, `SearchProviders`)

### 低優先級
- [x] Git 整合 (Status, Commit, Branch, Push/Pull, Graph, History)
- [x] 多主題支援 (`AppTheme`, Dark, Light, Cyberpunk 至少 3 主題)
- [x] 鍵盤快捷鍵 (Save, Find, Run, Build 等快捷鍵綁定)

### 品質與建置驗證
- [x] Zero TODO/FIXME 代碼打磨
- [x] Zero `fvm flutter analyze` issues
- [x] 100% Unit/Widget test suite 通過
- [x] `fvm flutter build apk` 乾淨產出 APK

---

## 參考資料

- [flutter_code_editor 範例](https://github.com/akvelon/flutter-code-editor/tree/main/example)
- [xterm.dart 文檔](https://pub.dev/packages/xterm)
- [Termux Plugin API](https://github.com/nicklockwood/termux-api)
- [Dart Analysis Server Protocol](https://github.com/nicklockwood/sdk/blob/main/pkg/analysis_server/doc/api.md)
