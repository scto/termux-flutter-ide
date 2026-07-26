# Project: termux-flutter-ide

## Architecture
- **Framework**: Flutter 3.38.5 (FVM)
- **State Management**: Riverpod 2.x Notifier pattern
- **IPC & Termux**: TermuxBridge (Android Intent IPC) + SSHService (dartssh2, port 8022) + Native PTY shell
- **Editor**: flutter_code_editor + flutter_highlight (Catppuccin Mocha, Light Latte, High Contrast Dark)
- **Terminal**: xterm.dart (4.0.0)
- **Navigation**: GoRouter (12.1.0)
- **Target**: Android ARM64 (compileSdk 34, targetSdk 34)

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | R1: Fix Analyze Issues | 0 warnings, 0 infos with `fvm flutter analyze` (un-ignore 18 rules in `analysis_options.yaml`) | M1 | ORIGINAL_REQUEST |
| 2 | R1: Pass All Tests | Fix failing test (`keyboard_shortcuts_test.dart`), pass all unit/widget tests | M1 | ORIGINAL_REQUEST |
| 3 | R1: Clean APK Build | Ensure `fvm flutter build apk` succeeds | M1 | ORIGINAL_REQUEST |
| 4 | R2: Termux Terminal Integration | Termux shell connection (PTY/TermuxBridge/SSH), stream output to TerminalWidget | M2 | ORIGINAL_REQUEST |
| 5 | R2: Flutter UI Trigger & Hot Reload | UI trigger for `flutter run` / `flutter build apk`, stream logs, VM Service URI auto-connect, Hot Reload ('r'/RPC) | M2 | ORIGINAL_REQUEST |
| 6 | R3: Dart Analyzer / LSP Integration | Start `dart analysis_server --lsp` over SSH, diagnostics, editor gutter markers, completion, go-to-def, hover | M3 | ORIGINAL_REQUEST |
| 7 | R4: Search Functionality | Project-wide search (Ctrl+Shift+F), results view with line/col jump, in-file search (Ctrl+F) & replace, shell escaping fix | M4 | ORIGINAL_REQUEST |
| 8 | R5: Git Integration | Branch/changed files display, status/diff visualization (staged vs unstaged), commit, branch switch, push/pull via SSH, fix duplicate provider | M5 | ORIGINAL_REQUEST |
| 9 | R6: Themes & Shortcuts | >=3 themes with SharedPreferences persistence, customizable/viewable shortcuts (Save, Undo, Redo, Find, Build, Run, etc.) | M6 | ORIGINAL_REQUEST |
| 10 | R7: Quality Polish & Review Check | Zero TODO/FIXME additions, update DEVELOPMENT.md checklist, AI/Code review assessment | M7 | ORIGINAL_REQUEST |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | M1: Analysis & Clean Build | R1: Fix 8 core analyze issues, un-ignore 18 rules, fix pubspec/tests | none | DONE |
| 2 | M2: Terminal & Execution | R2: Terminal shell session, flutter run / build apk UI execution, Hot Reload | M1 | DONE |
| 3 | M3: Dart Analyzer & LSP | R3: LSP server, diagnostics, gutter markers, completion, go-to-def, hover | M1 | DONE |
| 4 | M4: Search & Navigation | R4: Project search, jump to line/col, in-file search & replace, shell escaping | M1 | DONE |
| 5 | M5: Git Integration | R5: Git status, staged diff fix, commit, branch switch, SSH push/pull, duplicate provider fix | M1 | DONE |
| 6 | M6: Themes & Shortcuts | R6: 3 themes, SharedPreferences, keyboard shortcuts viewer & handler tests | M1 | DONE |
| 7 | M7: Final Polish & Audit | R7: Full test suite pass, zero TODO/FIXME, DEVELOPMENT.md update, AI review evaluation | M1-M6 | DONE |

## Code Layout
- `lib/termux/`: TermuxBridge, SSHService, Android compatibility
- `lib/terminal/`: TerminalSession, TerminalWidget, NativeTerminalService
- `lib/run/`: FlutterRunnerService, VMServiceManager, HotReloadControls
- `lib/services/`: LspService, SearchService
- `lib/editor/`: CodeEditorWidget, DiagnosticsNotifier, CompletionNotifier, FindReplaceBar, SnippetParser, HoverTooltipWidget
- `lib/search/`: SearchWidget, SearchProviders
- `lib/git/`: GitService, GitWidget, GitBranchNotifier, GitDiffDialog
- `lib/theme/`: AppTheme, AppThemeMode
- `lib/settings/`: SettingsPage, AppThemeNotifier, ShortcutViewer
- `lib/core/`: KeyboardShortcuts
- `test/`: Comprehensive unit and widget tests per module
