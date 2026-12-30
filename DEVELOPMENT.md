# Development guide

## Project structure

```
termux-flutter-ide/
├── lib/
│   ├── main.dart              # App entry point
│   ├── l10n/                  # Localization (ARB files EN/DE, global l10n getter)
│   ├── theme/
│   │   └── app_theme.dart     # Theme configuration
│   ├── core/
│   │   └── providers.dart     # Riverpod notifiers
│   ├── editor/
│   │   ├── editor_page.dart   # Main editor page
│   │   ├── code_editor_widget.dart
│   │   └── file_tabs_widget.dart
│   ├── file_manager/
│   │   └── file_tree_widget.dart
│   ├── terminal/
│   │   └── terminal_widget.dart
│   └── analyzer/              # Dart analyzer & LSP integration
│       └── ...
├── l10n.yaml                  # gen-l10n configuration
├── pubspec.yaml
└── .fvm/                      # FVM configuration
```

---

## Localization

- Template: `lib/l10n/app_en.arb`, German: `lib/l10n/app_de.arb`. English is the fallback for all other device
  languages.
- Generate after changes: `fvm flutter gen-l10n` (also runs automatically with `flutter run`/`build`).
- Use the global getter `l10n` (works without a `BuildContext`, e.g. in services and notifiers) or
  `context.l10n` in widgets.
- Placeholders use the type `Object`, e.g. `l10n.error(e)`.
- Do not translate strings that are compared with tool output (for example the `安裝完成` check in
  `setup_service.dart`, which matches the output of the install script).

---

## Available resources

### Code editor options

| Option | Notes | Link |
|------|------|------|
| flutter_code_editor | ✅ Used - 100+ languages | [GitHub](https://github.com/akvelon/flutter-code-editor) |
| Re-Editor | Lightweight alternative | [pub.dev](https://pub.dev/packages/re_editor) |
| Monaco (WebView) | VS Code core | Needs WebView integration |

### Termux integration options

1. **Intent communication** - exchange commands with Termux
2. **Plugin mechanism** - deep integration
3. **Socket IPC** - local communication

### Dart analyzer integration

```dart
// Uses dart analysis_server --lsp
```

---

## Development and feature progress (completed)

### High priority
- [x] Termux Intent communication (`TermuxBridge` & Intent IPC)
- [x] Real file system read/write (`FileSystemService`)
- [x] flutter run integration (`FlutterRunner` & SSH streaming)

### Medium priority
- [x] Dart Analysis Server integration (`LspService`, diagnostics, hover, definition)
- [x] Better completion (`LspCompletionItem`, editor gutter markers)
- [x] Search (project-wide and in-file search, replace, `SearchProviders`)

### Low priority
- [x] Git integration (status, commit, branch, push/pull, graph, history)
- [x] Multiple themes (`AppTheme`, dark, light, cyberpunk - at least 3 themes)
- [x] Keyboard shortcuts (save, find, run, build, ...)
- [x] User interface in English and German

### Quality and build verification
- [x] Zero TODO/FIXME left in the code
- [x] Zero `fvm flutter analyze` issues
- [x] Unit/widget test suite passing
- [x] `fvm flutter build apk` produces a clean APK

---

## References

- [flutter_code_editor example](https://github.com/akvelon/flutter-code-editor/tree/main/example)
- [xterm.dart documentation](https://pub.dev/packages/xterm)
- [Termux Plugin API](https://github.com/nicklockwood/termux-api)
- [Dart Analysis Server Protocol](https://github.com/nicklockwood/sdk/blob/main/pkg/analysis_server/doc/api.md)
