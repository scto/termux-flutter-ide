# Termux Flutter IDE

**Development, issues & merge requests:** https://gitlab.com/aa22396584/termux-flutter-ide  
**Mirror:** [Codeberg](https://codeberg.org/ImL1s/termux-flutter-ide)

**Languages:** English · [Deutsch](README_DE.md)

🚀 **A Flutter IDE on Android** - a complete Flutter development environment built on Termux

> 📖 **Documentation**
> - [Development guide](DEVELOPMENT.md) - project structure, open tasks
> - [Background & resources](docs/CONTEXT.md) - resource research, technical decisions, reference projects

## Vision

Together with [termux-flutter-wsl](https://gitlab.com/aa22396584/termux-flutter-wsl), this project brings a complete Flutter IDE to Android devices:

```
📱 Your Android device
    ↓
🖥️ Termux Flutter IDE
    ↓
✍️ Write code (syntax highlighting, completion)
    ↓
🔥 flutter run → Hot Reload!
    ↓
📦 flutter build apk → build the APK
    ↓
📲 Install and test right away
```

**No computer, no emulator, no cloud service needed!**

---

## Features and progress

### ✅ Phase 1: Foundation and architecture (done)
- [x] Flutter project structure compatible with FVM 3.38.5
- [x] Complete Riverpod state management architecture
- [x] Multiple themes (Catppuccin Mocha dark, Latte light, High Contrast Dark)
- [x] User interface in English and German (follows the device language, English fallback)

### ✅ Phase 2: Code editor (done)
- [x] `flutter_code_editor` integration (syntax highlighting for 100+ languages)
- [x] Multi-file tabs, change markers and saving
- [x] Editor diagnostic markers (tap errors/warnings for details)
- [x] Keyboard shortcut overview (`ShortcutViewer`)

### ✅ Phase 3: File and project management (done)
- [x] Project file tree widget integrated with the real file system (`FileSystemService`)
- [x] Create, delete and rename files/folders, quick search navigation
- [x] Tracking of unsaved changes (dirty files)

### ✅ Phase 4: Termux terminal and Flutter run integration (done)
- [x] Multi-session terminal widget (`xterm.dart`)
- [x] Dual-channel communication: Termux Bridge (Intent IPC) + SSH tunnel (dartssh2)
- [x] One-tap `flutter run` / `flutter build apk` with stdout/stderr streamed live to the terminal
- [x] Dart VM Service integration (port 54321) with Hot Reload and Hot Restart

### ✅ Phase 5: Dart analyzer & advanced IDE tools (done)
- [x] Dart Analysis Server integration (`--lsp`)
- [x] Live error and warning diagnostics
- [x] Go to Definition, hover tooltips, code completion (snippets)
- [x] Project-wide search and replace (Ctrl+Shift+F & Ctrl+F/H); tapping a result jumps to the line
- [x] Visual Git integration (changed files, diff dialog, commit, branch switching, push/pull)

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Termux Flutter IDE                       │
├─────────────────────────────────────────────────────────────┤
│  📝 Editor Layer                                             │
│  ├── flutter_code_editor (highlighting, folding)            │
│  ├── file_tabs_widget (multi-file tabs)                     │
│  └── CodeController (editor state)                          │
├─────────────────────────────────────────────────────────────┤
│  📁 File Manager Layer                                       │
│  ├── file_tree_widget (project structure)                   │
│  ├── file_picker (open project)                             │
│  └── path_provider (file system)                            │
├─────────────────────────────────────────────────────────────┤
│  🖥️ Terminal Layer                                           │
│  ├── xterm (terminal emulation)                             │
│  └── TermuxBridge (communication with Termux)               │
├─────────────────────────────────────────────────────────────┤
│  🔧 State Management                                         │
│  └── Riverpod 3.x (NotifierProvider)                         │
└─────────────────────────────────────────────────────────────┘
```

---

## Development environment

```bash
# Use FVM for a consistent Flutter version
fvm use 3.38.5

# Install dependencies
fvm flutter pub get

# Run
fvm flutter run

# Build an APK
fvm flutter build apk
```

### Translations

UI texts live in `lib/l10n/app_en.arb` (template) and `lib/l10n/app_de.arb`. After changing them run
`fvm flutter gen-l10n`. In code use the global getter `l10n` (`import 'package:termux_flutter_ide/l10n/l10n.dart';`),
e.g. `Text(l10n.settings)`. To add a language, add `app_<code>.arb` and the locale to `supportedAppLocales`.

---

## Dependencies

| Package | Version | Purpose |
|------|------|------|
| flutter_code_editor | 0.3.5 | Code editor core |
| flutter_highlight | 0.7.0 | Syntax highlighting |
| flutter_riverpod | 3.1.0 | State management |
| go_router | 17.0.1 | Routing |
| xterm | 4.0.0 | Terminal emulation |
| file_picker | 10.3.8 | File picker |
| path_provider | 2.1.5 | Paths |
| flutter_localizations | SDK | Localization (EN/DE) |

---

## Related projects

- [termux-flutter-wsl](https://gitlab.com/aa22396584/termux-flutter-wsl) - Flutter development environment for Termux ARM64
- [termux-app](https://github.com/termux/termux-app) - Android terminal emulator
- [flutter_code_editor](https://github.com/akvelon/flutter-code-editor) - Flutter code editor package

---

## Support

If this project saved you some time, you can [buy me a coffee](https://buymeacoffee.com/iml1s).

## License

MIT License
