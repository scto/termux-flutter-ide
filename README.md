# Termux Flutter IDE

**Development, Issues & Pull Requests:**  
https://github.com/aa22396584/termux-flutter-ide

**Mirrors:**  
[GitLab](https://gitlab.com/aa22396584/termux-flutter-ide) ·
[Codeberg](https://codeberg.org/ImL1s/termux-flutter-ide)


> **Why this GitHub home?** Public development moved here from [`ImL1s/termux-flutter-ide`](https://github.com/ImL1s/termux-flutter-ide) because that GitHub account is currently restricted (anonymous visitors get 404 on the profile and many assets). This is the same project. Please open Issues and Pull Requests here.

🚀 **Android 上的 Flutter IDE** - 基於 Termux 提供完整的 Flutter 開發環境

> 📖 **文檔**
> - [開發指南](DEVELOPMENT.md) - 專案結構、待辦任務
> - [背景與資源](docs/CONTEXT.md) - 資源研究、技術決策、參考專案

## 專案願景

結合 [termux-flutter-wsl](https://github.com/ImL1s/termux-flutter-wsl) 專案，在 Android 設備上實現完整的 Flutter IDE：

```
📱 你的 Android 設備
    ↓
🖥️ Termux Flutter IDE
    ↓
✍️ 編寫程式碼 (語法高亮、自動完成)
    ↓
🔥 flutter run → Hot Reload!
    ↓
📦 flutter build apk → 產出 APK
    ↓
📲 直接安裝測試
```

**不需要電腦、不需要模擬器、不需要雲端服務！**

---

## 功能與完成度

### ✅ Phase 1: 基礎框架與架構 (已完成)
- [x] Flutter 專案結構與 FVM 3.38.5 相容
- [x] 完整 Riverpod 狀態管理架構
- [x] 多主題系統（Catppuccin Mocha 深色、Light Latte 明亮、High Contrast Dark 高對比）

### ✅ Phase 2: 程式碼編輯器 (已完成)
- [x] 整合 `flutter_code_editor` (100+ 語言語法高亮)
- [x] 多檔案分頁管理、變更標記與動態儲存
- [x] 編輯器診斷 Marker (錯誤/警告點擊顯示詳情)
- [x] 快捷鍵面板索引與自訂 (`ShortcutViewer`)

### ✅ Phase 3: 檔案與專案管理 (已完成)
- [x] 專案檔案樹 Widget 與真實檔案系統 (`FileSystemService`) 整合
- [x] 檔案/資料夾新增、刪除、重新命名與快速搜尋導覽
- [x] 自動比對未儲存變更 (Dirty files tracking)

### ✅ Phase 4: Termux 終端與 Flutter 執行整合 (已完成)
- [x] 多 Session 終端機 Widget (`xterm.dart`)
- [x] Termux Bridge (Intent IPC) + SSH Tunnel (dartssh2) 雙通道通訊
- [x] 一鍵觸發 `flutter run` / `flutter build apk`，stdout/stderr 即時串流至終端
- [x] 整合 Dart VM Service (Port 54321)，支援 Hot Reload 與 Hot Restart

### ✅ Phase 5: Dart 分析器 & 高級 IDE 工具 (已完成)
- [x] 整合 Dart Analysis Server (`--lsp`)
- [x] 即時錯誤與警告診斷 (Diagnostics)
- [x] 跳轉到定義 (Go to Definition)、類型懸浮提示 (Hover Tooltip)、程式碼補全 (Snippets)
- [x] 全專案文字搜尋與取代 (Ctrl+Shift+F & Ctrl+F/H)，結果點擊跳轉至目標行號
- [x] Visual Git 整合 (Status 變更檔清單、Diff 對話框、Commit、Branch 切換與 Push/Pull)

---

## 技術架構

```
┌─────────────────────────────────────────────────────────────┐
│                     Termux Flutter IDE                       │
├─────────────────────────────────────────────────────────────┤
│  📝 Editor Layer                                             │
│  ├── flutter_code_editor (語法高亮、摺疊)                     │
│  ├── file_tabs_widget (多檔案分頁)                           │
│  └── CodeController (編輯狀態管理)                            │
├─────────────────────────────────────────────────────────────┤
│  📁 File Manager Layer                                       │
│  ├── file_tree_widget (專案結構)                              │
│  ├── file_picker (開啟專案)                                   │
│  └── path_provider (檔案系統)                                 │
├─────────────────────────────────────────────────────────────┤
│  🖥️ Terminal Layer                                           │
│  ├── xterm (終端機模擬)                                       │
│  └── TermuxBridge (與 Termux 通訊)                           │
├─────────────────────────────────────────────────────────────┤
│  🔧 State Management                                         │
│  └── Riverpod 3.x (NotifierProvider)                         │
└─────────────────────────────────────────────────────────────┘
```

---

## 開發環境

```bash
# 使用 FVM 確保一致的 Flutter 版本
fvm use 3.38.5

# 安裝依賴
fvm flutter pub get

# 運行
fvm flutter run

# 建置 APK
fvm flutter build apk
```

---

## 依賴套件

| 套件 | 版本 | 用途 |
|------|------|------|
| flutter_code_editor | 0.3.5 | 程式碼編輯器核心 |
| flutter_highlight | 0.7.0 | 語法高亮 |
| flutter_riverpod | 3.1.0 | 狀態管理 |
| go_router | 17.0.1 | 路由管理 |
| xterm | 4.0.0 | 終端機模擬 |
| file_picker | 10.3.8 | 檔案選擇器 |
| path_provider | 2.1.5 | 路徑管理 |

---

## 相關專案

- [termux-flutter-wsl](https://github.com/ImL1s/termux-flutter-wsl) - Termux ARM64 Flutter 開發環境
- [termux-app](https://github.com/termux/termux-app) - Android 終端模擬器
- [flutter_code_editor](https://github.com/akvelon/flutter-code-editor) - Flutter 程式碼編輯器套件

---

## 支持

如果這個專案幫你省了點時間，可以[請我喝杯咖啡](https://buymeacoffee.com/iml1s)。

## 授權

MIT License
