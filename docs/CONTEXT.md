# Project background and resource research

## 📋 Origin

This project combines the following two projects into a complete Flutter IDE on Android:

1. **[termux-app](https://github.com/termux/termux-app)** - Android terminal emulator
2. **[termux-flutter-wsl](https://gitlab.com/aa22396584/termux-flutter-wsl)** - the first complete Flutter development environment for Termux

### What termux-flutter-wsl can do

```
📱 Android device
    ↓
🖥️ Termux terminal
    ↓
✍️ Write code (vim/nano/code-server)
    ↓
🔥 flutter run → Hot Reload!
    ↓
📦 flutter build apk → build the APK
    ↓
📲 Install and test right away
```

**Highlights:**
- Full support for Flutter 3.35.0+
- `flutter build apk` runs natively on ARM64
- Hot Reload support
- No computer, emulator or cloud service needed

---

## 🔍 Research results

### Option 1: Native Flutter editor (✅ chosen)

Build the IDE UI directly with Flutter:

| Package | Features | Link |
|------|------|------|
| **flutter_code_editor** | Syntax highlighting for 100+ languages, code folding, completion, themes | [akvelon/flutter-code-editor](https://github.com/akvelon/flutter-code-editor) |
| **Re-Editor** | Lightweight text/code editor | [pub.dev](https://pub.dev/packages/re_editor) |
| **syntax_highlight** | Syntax highlighting with TextMate rules | [pub.dev](https://pub.dev/packages/syntax_highlight) |
| **xterm** | Terminal emulator | [pub.dev](https://pub.dev/packages/xterm) |

### Option 2: Web editor integration

| Tool | Notes | Use case |
|------|------|----------|
| **code-server** | VS Code for the web, runs in Termux | Full VS Code experience |
| **Monaco Editor** | VS Code's editor core | Embedded via WebView |

### Option 3: Existing Android editors

| App | Notes | Link |
|------|------|------|
| **Acode** | Open source Android code editor with Dart support | [acode.app](https://acode.app) |
| **Acode Dart Plugin** | Dart language support, completion, formatting | [acode.app/plugin](https://acode.app/plugin/acode.dart) |

---

## 🏗️ Technical decisions

### Why a native Flutter IDE?

1. ✅ `flutter_code_editor` provides complete editing features out of the box
2. ✅ Deep integration with Termux (via Intent or plugin)
3. ✅ Best performance with a native UI
4. ✅ Works seamlessly with `termux-flutter-wsl`
5. ✅ Can be extended to other platforms later

### Package versions used (latest as of 2024-12)

| Package | Version | Notes |
|------|------|------|
| flutter_code_editor | 0.3.5 | Released 2025-09 |
| flutter_riverpod | 3.1.0 | Released 2025-12, uses the new Notifier API |
| go_router | 17.0.1 | Latest in 2025 |
| xterm | 4.0.0 | Released 2024-02 |
| file_picker | 10.3.8 | Latest in 2025 |

---

## 🔗 Termux integration options

### Option A: Intent communication

```dart
// Send a command to Termux
Intent intent = Intent();
intent.setClassName("com.termux", "com.termux.app.RunCommandService");
intent.setAction("com.termux.RUN_COMMAND");
intent.putExtra("com.termux.RUN_COMMAND_PATH", "/data/data/com.termux/files/usr/bin/flutter");
intent.putExtra("com.termux.RUN_COMMAND_ARGUMENTS", ["run"]);
```

### Option B: Termux:API integration

Use the [termux-api](https://github.com/termux/termux-api) package for deeper system integration.

### Option C: Socket IPC

Local Unix socket communication, suited for complex two-way data exchange.

---

## 📚 Reference projects

### Core dependencies
- [flutter_code_editor](https://github.com/akvelon/flutter-code-editor) - code editor package
- [xterm.dart](https://github.com/nicklockwood/xterm.dart) - terminal emulation
- [riverpod](https://riverpod.dev) - state management

### Related projects
- [termux-flutter-wsl](https://gitlab.com/aa22396584/termux-flutter-wsl) - Flutter environment for Termux
- [termux-app](https://github.com/termux/termux-app) - Android terminal emulator
- [termux-api](https://github.com/termux/termux-api) - Termux API package
- [code-server](https://github.com/coder/code-server) - VS Code for the web

### Inspiration
- [Acode](https://github.com/nicklockwood/Acode) - open source Android code editor
- [DartPad](https://dartpad.dev) - online Dart/Flutter editor

---

## 📝 Development notes

### 2024-12-30 Initial setup

- Created the Flutter project with FVM 3.38.5
- Integrated flutter_code_editor 0.3.5
- Built the basic UI: editor, file tree, terminal
- Used Riverpod 3.x NotifierProvider (StateProvider is deprecated)
- APK build succeeded

### TODO (at that time)

1. **Termux Bridge** - communication with Termux
2. **File system** - real file read/write
3. **Dart analyzer** - Analysis Server integration
4. **Project management** - open/create projects
