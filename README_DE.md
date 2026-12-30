# Termux Flutter IDE

**Entwicklung, Issues & Merge Requests:** https://gitlab.com/aa22396584/termux-flutter-ide  
**Spiegel:** [Codeberg](https://codeberg.org/ImL1s/termux-flutter-ide)

**Sprachen:** [English](README.md) · Deutsch

🚀 **Eine Flutter-IDE auf Android** – eine vollständige Flutter-Entwicklungsumgebung auf Basis von Termux

> 📖 **Dokumentation** (Englisch)
> - [Entwicklerleitfaden](DEVELOPMENT.md) – Projektstruktur, offene Aufgaben
> - [Hintergrund & Ressourcen](docs/CONTEXT.md) – Recherche, technische Entscheidungen, Referenzprojekte

## Vision

Zusammen mit [termux-flutter-wsl](https://gitlab.com/aa22396584/termux-flutter-wsl) bringt dieses Projekt eine vollständige Flutter-IDE auf Android-Geräte:

```
📱 Dein Android-Gerät
    ↓
🖥️ Termux Flutter IDE
    ↓
✍️ Code schreiben (Syntaxhervorhebung, Vervollständigung)
    ↓
🔥 flutter run → Hot Reload!
    ↓
📦 flutter build apk → APK bauen
    ↓
📲 Direkt installieren und testen
```

**Kein Computer, kein Emulator, kein Cloud-Dienst nötig!**

---

## Funktionen und Stand

### ✅ Phase 1: Grundgerüst und Architektur (fertig)
- [x] Flutter-Projektstruktur kompatibel mit FVM 3.38.5
- [x] Vollständige Riverpod-Zustandsverwaltung
- [x] Mehrere Designs (Catppuccin Mocha dunkel, Latte hell, High Contrast Dark)
- [x] Oberfläche auf Englisch und Deutsch (folgt der Gerätesprache, sonst Englisch)

### ✅ Phase 2: Code-Editor (fertig)
- [x] Integration von `flutter_code_editor` (Syntaxhervorhebung für über 100 Sprachen)
- [x] Mehrere Dateien in Tabs, Änderungsmarkierungen und Speichern
- [x] Diagnose-Markierungen im Editor (Tipp auf Fehler/Warnung zeigt Details)
- [x] Übersicht der Tastenkürzel (`ShortcutViewer`)

### ✅ Phase 3: Datei- und Projektverwaltung (fertig)
- [x] Dateibaum des Projekts, angebunden an das echte Dateisystem (`FileSystemService`)
- [x] Dateien/Ordner anlegen, löschen, umbenennen, Schnellsuche
- [x] Erkennung ungespeicherter Änderungen (Dirty Files)

### ✅ Phase 4: Termux-Terminal und Flutter-Ausführung (fertig)
- [x] Terminal mit mehreren Sitzungen (`xterm.dart`)
- [x] Zwei Kommunikationswege: Termux Bridge (Intent-IPC) + SSH-Tunnel (dartssh2)
- [x] `flutter run` / `flutter build apk` mit einem Tipp, stdout/stderr live im Terminal
- [x] Anbindung an den Dart VM Service (Port 54321) mit Hot Reload und Hot Restart

### ✅ Phase 5: Dart-Analyzer & erweiterte IDE-Werkzeuge (fertig)
- [x] Integration des Dart Analysis Server (`--lsp`)
- [x] Fehler und Warnungen in Echtzeit
- [x] Zur Definition springen, Hover-Infos, Code-Vervollständigung (Snippets)
- [x] Suchen und Ersetzen im ganzen Projekt (Strg+Umschalt+F & Strg+F/H), Tipp auf Treffer springt zur Zeile
- [x] Visuelle Git-Integration (geänderte Dateien, Diff-Dialog, Commit, Branch-Wechsel, Push/Pull)

---

## Architektur

```
┌─────────────────────────────────────────────────────────────┐
│                     Termux Flutter IDE                       │
├─────────────────────────────────────────────────────────────┤
│  📝 Editor-Schicht                                           │
│  ├── flutter_code_editor (Hervorhebung, Faltung)            │
│  ├── file_tabs_widget (Datei-Tabs)                          │
│  └── CodeController (Editor-Zustand)                        │
├─────────────────────────────────────────────────────────────┤
│  📁 Dateiverwaltung                                          │
│  ├── file_tree_widget (Projektstruktur)                     │
│  ├── file_picker (Projekt öffnen)                           │
│  └── path_provider (Dateisystem)                            │
├─────────────────────────────────────────────────────────────┤
│  🖥️ Terminal-Schicht                                         │
│  ├── xterm (Terminalemulation)                              │
│  └── TermuxBridge (Kommunikation mit Termux)                │
├─────────────────────────────────────────────────────────────┤
│  🔧 Zustandsverwaltung                                       │
│  └── Riverpod 3.x (NotifierProvider)                         │
└─────────────────────────────────────────────────────────────┘
```

---

## Entwicklungsumgebung

```bash
# FVM für eine einheitliche Flutter-Version
fvm use 3.38.5

# Abhängigkeiten installieren
fvm flutter pub get

# Starten
fvm flutter run

# APK bauen
fvm flutter build apk
```

### Übersetzungen

Die Texte der Oberfläche liegen in `lib/l10n/app_en.arb` (Vorlage) und `lib/l10n/app_de.arb`. Nach Änderungen
`fvm flutter gen-l10n` ausführen. Im Code den globalen Getter `l10n` nutzen
(`import 'package:termux_flutter_ide/l10n/l10n.dart';`), z. B. `Text(l10n.settings)`. Für eine weitere Sprache
`app_<code>.arb` anlegen und die Locale in `supportedAppLocales` eintragen.

---

## Abhängigkeiten

| Paket | Version | Zweck |
|------|------|------|
| flutter_code_editor | 0.3.5 | Kern des Code-Editors |
| flutter_highlight | 0.7.0 | Syntaxhervorhebung |
| flutter_riverpod | 3.1.0 | Zustandsverwaltung |
| go_router | 17.0.1 | Routing |
| xterm | 4.0.0 | Terminalemulation |
| file_picker | 10.3.8 | Dateiauswahl |
| path_provider | 2.1.5 | Pfade |
| flutter_localizations | SDK | Lokalisierung (EN/DE) |

---

## Verwandte Projekte

- [termux-flutter-wsl](https://gitlab.com/aa22396584/termux-flutter-wsl) – Flutter-Entwicklungsumgebung für Termux ARM64
- [termux-app](https://github.com/termux/termux-app) – Terminal-Emulator für Android
- [flutter_code_editor](https://github.com/akvelon/flutter-code-editor) – Code-Editor-Paket für Flutter

---

## Unterstützung

Wenn dir dieses Projekt Zeit gespart hat, kannst du [mir einen Kaffee spendieren](https://buymeacoffee.com/iml1s).

## Lizenz

MIT-Lizenz
