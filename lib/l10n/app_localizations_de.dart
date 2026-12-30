// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Termux Flutter IDE';

  @override
  String get quickFix => 'Schnellkorrektur';

  @override
  String get noQuickFixesAvailable => 'Keine Schnellkorrekturen verfügbar';

  @override
  String get searchSymbolsClassFunction => 'Symbole suchen: Klasse, Funktion …';

  @override
  String get keyboardShortcuts => 'Tastenkürzel';

  @override
  String get recentFiles => 'Zuletzt geöffnet';

  @override
  String get clear => 'Leeren';

  @override
  String error(Object error) {
    return 'Fehler: $error';
  }

  @override
  String get noRecentFiles => 'Keine zuletzt geöffneten Dateien';

  @override
  String get addDependency => 'Abhängigkeit hinzufügen';

  @override
  String get searchPackagesOnPubDev => 'Pakete auf pub.dev suchen …';

  @override
  String get toggleReplace => 'Ersetzen ein-/ausblenden';

  @override
  String get search => 'Suchen …';

  @override
  String get previous => 'Vorheriger';

  @override
  String get next => 'Nächster';

  @override
  String get matchCase => 'Groß-/Kleinschreibung beachten';

  @override
  String get wholeWord => 'Ganzes Wort';

  @override
  String get regularExpression => 'Regulärer Ausdruck';

  @override
  String get close => 'Schließen';

  @override
  String get replace => 'Ersetzen …';

  @override
  String get replace2 => 'Ersetzen';

  @override
  String get replaceAll => 'Alle ersetzen';

  @override
  String get typeACommand => 'Befehl eingeben …';

  @override
  String get flutterIsNotInstalled => 'Flutter ist nicht installiert';

  @override
  String get toCreateAFlutterProjectInstall =>
      'Um ein Flutter-Projekt anzulegen, installiere zuerst das Flutter SDK in Termux.';

  @override
  String get later => 'Später';

  @override
  String get runTheInstallCommandInTermux =>
      'Führe den Installationsbefehl in Termux aus';

  @override
  String get manualInstall => 'Manuell installieren';

  @override
  String get installNow => 'Jetzt installieren';

  @override
  String get codeActions => 'Code-Aktionen';

  @override
  String get noActionsAvailable => 'Keine Aktionen verfügbar';

  @override
  String get moveCursorToALineWith =>
      'Setze den Cursor in eine Zeile mit Problemen, um Vorschläge zu sehen';

  @override
  String get failedToLoadActions => 'Aktionen konnten nicht geladen werden';

  @override
  String applying(Object title) {
    return 'Wird angewendet: $title';
  }

  @override
  String get actionAppliedSuccessfully => '✓ Aktion angewendet';

  @override
  String failedToApplyAction(Object error) {
    return 'Aktion fehlgeschlagen: $error';
  }

  @override
  String get quickInfo => 'Kurzinfo';

  @override
  String get noHoverInformationAvailable => 'Keine Informationen verfügbar';

  @override
  String get projectHealth => 'Projektzustand';

  @override
  String get explorer => 'Explorer';

  @override
  String get search2 => 'Suche';

  @override
  String get sourceControl => 'Versionsverwaltung';

  @override
  String get runAndDebug => 'Ausführen und Debuggen';

  @override
  String get commandPalette => 'Befehlspalette';

  @override
  String get aiAssistant => 'KI-Assistent';

  @override
  String get settings => 'Einstellungen';

  @override
  String get cut => 'Ausschneiden';

  @override
  String get copy => 'Kopieren';

  @override
  String get paste => 'Einfügen';

  @override
  String get selectAll => 'Alles auswählen';

  @override
  String get format => 'Formatieren';

  @override
  String get variables => 'VARIABLEN';

  @override
  String get watch => 'BEOBACHTEN';

  @override
  String get callStack => 'AUFRUFLISTE';

  @override
  String get breakpoints => 'HALTEPUNKTE';

  @override
  String get stepOver => 'Prozedurschritt';

  @override
  String get stepInto => 'Einzelschritt';

  @override
  String get stepOut => 'Ausführen bis Rücksprung';

  @override
  String get stop => 'Stopp';

  @override
  String get noVariables => 'Keine Variablen';

  @override
  String get noCallStack => 'Keine Aufrufliste';

  @override
  String get noBreakpoints => 'Keine Haltepunkte';

  @override
  String line(Object line) {
    return 'Zeile $line';
  }

  @override
  String condition(Object condition) {
    return 'Bedingung: $condition';
  }

  @override
  String get noWatchExpressions => 'Keine Überwachungsausdrücke';

  @override
  String get addWatch => 'Überwachung hinzufügen';

  @override
  String get add => 'Hinzufügen';

  @override
  String get addWatchExpression => 'Überwachungsausdruck hinzufügen';

  @override
  String get eGMyvariableLength => 'z. B. myVariable.length';

  @override
  String get cancel => 'Abbrechen';

  @override
  String result(Object result) {
    return 'Ergebnis: $result';
  }

  @override
  String get evaluateExpression => 'Ausdruck auswerten …';

  @override
  String get projectCreated => 'Projekt angelegt';

  @override
  String get unknownError => 'Unbekannter Fehler';

  @override
  String failedToCreateProject(Object error) {
    return 'Projekt konnte nicht angelegt werden: $error';
  }

  @override
  String get createNewFlutterProject => 'Neues Flutter-Projekt anlegen';

  @override
  String get projectNameSnakeCase => 'Projektname (snake_case)';

  @override
  String get pleaseEnterAName => 'Bitte einen Namen eingeben';

  @override
  String get theNameMustStartWithA =>
      'Der Name muss mit einem Kleinbuchstaben beginnen und darf nur Kleinbuchstaben, Ziffern und Unterstriche enthalten';

  @override
  String get organizationId => 'Organisations-ID';

  @override
  String get pleaseEnterAnOrganizationId =>
      'Bitte eine Organisations-ID eingeben';

  @override
  String location(Object initialPath) {
    return 'Ort: $initialPath';
  }

  @override
  String get creating => 'Wird angelegt …';

  @override
  String get create => 'Anlegen';

  @override
  String get noProblemsDetected => 'Keine Probleme gefunden';

  @override
  String lineColumn(Object startLine, Object startColumn) {
    return 'Zeile $startLine, Spalte $startColumn';
  }

  @override
  String errorLoadingFile(Object error) {
    return 'Fehler beim Laden der Datei: $error';
  }

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get noFileSelected => 'Keine Datei ausgewählt';

  @override
  String get openProjectFolder => 'Projektordner öffnen';

  @override
  String saved(Object currentFilePath) {
    return 'Gespeichert: $currentFilePath';
  }

  @override
  String get saveFailed => 'Speichern fehlgeschlagen';

  @override
  String saveError(Object error) {
    return 'Fehler beim Speichern: $error';
  }

  @override
  String diagnosticsOnLine(Object line) {
    return 'Meldungen in Zeile $line';
  }

  @override
  String lineCol(
      Object severity, Object code, Object startLine, Object startColumn) {
    return '$severity$code (Zeile $startLine, Spalte $startColumn)';
  }

  @override
  String editBreakpointAtLine(Object line) {
    return 'Haltepunkt in Zeile $line bearbeiten';
  }

  @override
  String get conditionOptional => 'Bedingung (optional)';

  @override
  String get eGI5 => 'z. B. i > 5';

  @override
  String get save => 'Speichern';

  @override
  String references(Object symbolName) {
    return 'Verwendungen: $symbolName';
  }

  @override
  String found(Object references) {
    return '$references gefunden';
  }

  @override
  String get noReferencesFound => 'Keine Verwendungen gefunden';

  @override
  String get noFilesOpen => 'Keine Dateien geöffnet';

  @override
  String get runFlutterApp => 'Flutter-App ausführen';

  @override
  String get buildApk => 'APK bauen';

  @override
  String get toggleTerminal => 'Terminal ein-/ausblenden';

  @override
  String get toggleAiAssistant => 'KI-Assistent ein-/ausblenden';

  @override
  String get saveFile => 'Datei speichern';

  @override
  String get newFlutterProject => 'Neues Flutter-Projekt';

  @override
  String get addDependencyPubspecAssist =>
      'Abhängigkeit hinzufügen (Pubspec Assist)';

  @override
  String get goToDefinition => 'Zur Definition springen';

  @override
  String get findReferences => 'Verwendungen suchen';

  @override
  String get formatDocument => 'Dokument formatieren';

  @override
  String get findInFile => 'In Datei suchen';

  @override
  String get replaceInFile => 'In Datei ersetzen';

  @override
  String get searchInWorkspace => 'Im Arbeitsbereich suchen';

  @override
  String get renameSymbol => 'Symbol umbenennen';

  @override
  String get searchSymbols => 'Symbole suchen';

  @override
  String get verifyFlutterToolchain => 'Flutter-Toolchain prüfen';

  @override
  String get run => 'Ausführen';

  @override
  String get terminal => 'Terminal';

  @override
  String get problems => 'Probleme';

  @override
  String get debug => 'Debuggen';

  @override
  String get runner => 'Runner';

  @override
  String get termuxFlutterIde => 'Termux Flutter IDE';

  @override
  String get flutterRun => 'Flutter ausführen';

  @override
  String get verifyFlutter => 'Flutter prüfen';

  @override
  String get openFolder => 'Ordner öffnen';

  @override
  String get cloneFromGithub => 'Von GitHub klonen';

  @override
  String get runProject => 'Projekt ausführen';

  @override
  String get noProjectOpen => 'Kein Projekt geöffnet';

  @override
  String get setupWizard => 'Einrichtungsassistent';

  @override
  String get terminal2 => 'TERMINAL';

  @override
  String get problems2 => 'PROBLEME';

  @override
  String get hidePanel => 'Bereich ausblenden';

  @override
  String get closePanel => 'Bereich schließen';

  @override
  String get runningFlutterDoctor => 'flutter doctor läuft …';

  @override
  String get flutterToolchainVerification => 'Prüfung der Flutter-Toolchain';

  @override
  String success(Object success) {
    return 'Erfolgreich: $success';
  }

  @override
  String exitCode(Object exitCode) {
    return 'Exit-Code: $exitCode';
  }

  @override
  String get output => 'Ausgabe:';

  @override
  String get error2 => 'Fehler:';

  @override
  String get noProjectOpen2 => 'Kein Projekt geöffnet';

  @override
  String get runningFlutterRequiresAnOpenProject =>
      'Zum Ausführen von Flutter muss ein Projekt geöffnet sein.\n\nÖffne einen Projektordner über den Explorer.';

  @override
  String get preparingProjectEnvironment =>
      'Projektumgebung wird vorbereitet …';

  @override
  String get noDefinitionFound => 'Keine Definition gefunden';

  @override
  String get placeCursorOnASymbolTo =>
      'Setze den Cursor auf ein Symbol, um es umzubenennen.';

  @override
  String get newName => 'Neuer Name';

  @override
  String get rename => 'Umbenennen';

  @override
  String get renameFailedOrSymbolNotFound =>
      'Umbenennen fehlgeschlagen oder Symbol nicht gefunden.';

  @override
  String renamedToEditsInFiles(
      Object result, Object editsApplied, Object filesChanged) {
    return 'Umbenannt in „$result“ ($editsApplied Änderungen in $filesChanged Dateien)';
  }

  @override
  String renamedTo(Object result) {
    return 'Umbenannt in „$result“';
  }

  @override
  String thisIsASimulatedAiResponse(Object message) {
    return 'Das ist eine simulierte KI-Antwort.\nDu hast geschrieben: „$message“\n\nIch kann dir beim Programmieren, Erklären von Code und Debuggen helfen.';
  }

  @override
  String get hiIMYourAiCoding =>
      'Hallo! Ich bin dein KI-Programmierassistent. Wobei kann ich helfen?';

  @override
  String anErrorOccurred(Object error) {
    return 'Ein Fehler ist aufgetreten: $error';
  }

  @override
  String get aiAssistant2 => 'KI-ASSISTENT';

  @override
  String get clearChat => 'Chat leeren';

  @override
  String get askAiAnything => 'Frag die KI …';

  @override
  String get runningSystemCheck => 'Systemprüfung läuft …';

  @override
  String get allTestsFinished => '\n🎉 Alle Tests abgeschlossen!';

  @override
  String testFailed(Object error) {
    return '❌ Test fehlgeschlagen: $error';
  }

  @override
  String get test1TermuxbridgeBasics =>
      '\n[Test 1] TermuxBridge-Grundfunktionen';

  @override
  String get checkingTermuxInstallation =>
      '📱 Termux-Installation wird geprüft …';

  @override
  String get termuxIsInstalled => '✅ Termux ist installiert';

  @override
  String get termuxIsNotInstalled => '❌ Termux ist nicht installiert';

  @override
  String get gettingUid => '🔢 UID wird ermittelt …';

  @override
  String get checkingExternalAppsPermission =>
      '🔍 Berechtigung für externe Apps wird geprüft …';

  @override
  String status(Object status) {
    return '  Status: $status';
  }

  @override
  String get allowExternalAppsMustBeEnabled =>
      '⚠️ allow-external-apps muss aktiviert werden';

  @override
  String get openingTermux => '📱 Termux wird geöffnet …';

  @override
  String get enableAllowExternalAppsInThe =>
      '💡 Aktiviere „Allow external apps“ in den Termux-Einstellungen';

  @override
  String get waiting10Seconds => '⏳ 10 Sekunden warten …';

  @override
  String get runningWhoami => '👤 whoami wird ausgeführt …';

  @override
  String whoamiFailedExitcode(Object exitCode) {
    return '❌ whoami fehlgeschlagen: exitCode=$exitCode';
  }

  @override
  String get test2AutomaticSshSetup =>
      '\n[Test 2] Automatische SSH-Einrichtung';

  @override
  String get runningSetuptermuxssh => '⚙️ setupTermuxSSH wird ausgeführt …';

  @override
  String get sshSetUp => '✅ SSH eingerichtet';

  @override
  String get automaticSetupFailedTryingManualCommands =>
      '⚠️ Automatische Einrichtung fehlgeschlagen, versuche manuelle Befehle …';

  @override
  String get installingOpenssh => '📦 openssh wird installiert …';

  @override
  String get installed => '  ✓ Installiert';

  @override
  String get installationFailed => '  ✗ Installation fehlgeschlagen';

  @override
  String get startingSshd => '🔐 sshd wird gestartet …';

  @override
  String get started => '  ✓ Gestartet';

  @override
  String get startFailed => '  ✗ Start fehlgeschlagen';

  @override
  String get waiting5SecondsForSshdTo =>
      '⏳ 5 Sekunden warten, bis sshd bereit ist …';

  @override
  String get test3SshConnection => '\n[Test 3] SSH-Verbindung';

  @override
  String get connecting => '🔐 Verbindung wird aufgebaut …';

  @override
  String get sshConnected => '✅ SSH verbunden!';

  @override
  String user(Object trim) {
    return '  Benutzer: $trim';
  }

  @override
  String get sshConnectionFailed => '❌ SSH-Verbindung fehlgeschlagen';

  @override
  String sshError(Object error) {
    return '❌ SSH-Fehler: $error';
  }

  @override
  String get diagnosing => '🔍 Diagnose läuft …';

  @override
  String get restartingSshdAndRetrying =>
      '🔄 sshd wird neu gestartet, neuer Versuch …';

  @override
  String get retrySucceeded => '✅ Neuer Versuch erfolgreich';

  @override
  String get retryFailed => '❌ Neuer Versuch fehlgeschlagen';

  @override
  String get test4CommandExecution => '\n[Test 4] Befehlsausführung';

  @override
  String get failed => '  ❌ Fehlgeschlagen';

  @override
  String get pwdFailed => '  ❌ pwd fehlgeschlagen';

  @override
  String get n3FileOperations => '3️⃣ Dateioperationen:';

  @override
  String get writeReadDeleteSucceeded =>
      '  ✅ Schreiben/Lesen/Löschen erfolgreich';

  @override
  String get fileOperationsFailed => '  ❌ Dateioperationen fehlgeschlagen';

  @override
  String get termuxCoreServiceTests => 'Tests der Termux-Kerndienste';

  @override
  String get testsRunning => 'Tests laufen …';

  @override
  String get runAllTests => 'Alle Tests ausführen';

  @override
  String get termuxTests => 'Termux-Tests';

  @override
  String get termuxDebug => '🔧 Termux-Debug';

  @override
  String get clearResults => 'Ergebnisse leeren';

  @override
  String get enterCustomCommand => 'Eigenen Befehl eingeben …';

  @override
  String get output2 => '📤 Ausgabe:';

  @override
  String get tapInTheTopRightTo =>
      'Tippe oben rechts auf ▶, um alle Tests auszuführen,\noder gib einen eigenen Befehl ein';

  @override
  String get running => 'Läuft …';

  @override
  String get n1TermuxInstallationCheck => '1. Termux-Installation';

  @override
  String get installed2 => '✅ Installiert';

  @override
  String get notInstalled => '❌ Nicht installiert';

  @override
  String get enabled => '✅ Aktiviert';

  @override
  String notEnabled(Object status) {
    return '❌ Nicht aktiviert ($status)';
  }

  @override
  String get n3OverlayPermission => '3. Overlay-Berechtigung';

  @override
  String get granted => '✅ Erteilt';

  @override
  String get notGranted => '⚠️ Nicht erteilt';

  @override
  String get n4TermuxEnvironmentVariables => '4. Termux-Umgebungsvariablen';

  @override
  String get ok => '✅ In Ordnung';

  @override
  String get problem => '❌ Fehlerhaft';

  @override
  String get n5SshServiceStatus => '5. Status des SSH-Dienstes';

  @override
  String get running2 => '✅ Läuft';

  @override
  String get notStarted => '⚠️ Nicht gestartet';

  @override
  String get n6BasicCommandEcho => '6. Einfacher Befehl (echo)';

  @override
  String get success2 => '✅ Erfolgreich';

  @override
  String failedExit(Object exitCode) {
    return '❌ Fehlgeschlagen (Exit $exitCode)';
  }

  @override
  String get n7FileSystemLs => '7. Dateisystem (ls)';

  @override
  String get failed2 => '❌ Fehlgeschlagen';

  @override
  String get n8PathCheck => '8. PATH-Prüfung';

  @override
  String get correct => '✅ Korrekt';

  @override
  String get possiblyWrong => '⚠️ Möglicherweise fehlerhaft';

  @override
  String get n9FlutterInstallation => '9. Flutter-Installation';

  @override
  String get notInstalled2 => '⚠️ Nicht installiert';

  @override
  String get exception => '❌ Ausnahme';

  @override
  String get pleaseOpenAProjectFirst => 'Bitte zuerst ein Projekt öffnen';

  @override
  String get restartSession => 'Sitzung neu starten';

  @override
  String get noActiveSession => 'Keine aktive Sitzung';

  @override
  String get newSession => 'Neue Sitzung';

  @override
  String get retryConnection => 'Verbindung erneut versuchen';

  @override
  String get termuxNotInstalled => 'Termux ist nicht installiert';

  @override
  String get thisIdeRequiresTermuxToProvide =>
      'Diese IDE braucht Termux als Linux-Umgebung.';

  @override
  String get installTermuxFDroid => 'Termux installieren (F-Droid)';

  @override
  String get iHaveInstalledItRetry => 'Installiert – erneut versuchen';

  @override
  String get explorer2 => 'EXPLORER';

  @override
  String get noFolderOpened => 'Kein Ordner geöffnet';

  @override
  String get noFiles => 'Keine Dateien';

  @override
  String get newFile => 'Neue Datei';

  @override
  String get newFolder => 'Neuer Ordner';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get delete => 'Löschen';

  @override
  String areYouSureYouWantTo(Object item) {
    return 'Möchtest du „$item“ wirklich löschen?';
  }

  @override
  String failedToOpenFolderBrowser(Object error) {
    return 'Ordnerauswahl konnte nicht geöffnet werden: $error';
  }

  @override
  String get fixPermissions => 'Berechtigungen reparieren';

  @override
  String get folderName => 'Ordnername';

  @override
  String get selectProjectFolder => 'Projektordner auswählen';

  @override
  String get goUp => 'Nach oben';

  @override
  String get noSubdirectories => 'Keine Unterordner';

  @override
  String get selectThisFolder => 'Diesen Ordner wählen';

  @override
  String get xiaomiRedmiPoco => 'Xiaomi/Redmi/POCO';

  @override
  String get turnOffBatterySaverChooseNo =>
      '„Energiesparen“ ausschalten – „Keine Einschränkungen“ wählen';

  @override
  String get enableAutostart => '„Autostart“ aktivieren';

  @override
  String get lockTermuxInTheRecentApps =>
      'Termux in der Liste der letzten Apps sperren (nach unten ziehen)';

  @override
  String get settingsBatteryPerformanceScenarioSettings =>
      'Einstellungen → Akku & Leistung → Szenarien';

  @override
  String get huaweiHonor => 'Huawei/Honor';

  @override
  String get findTermuxSwitchToManageManually =>
      'Termux suchen → auf „Manuell verwalten“ umstellen';

  @override
  String get enableAllThreeOptionsAutoLaunch =>
      'Alle drei Optionen aktivieren (Autostart, Start durch andere Apps, im Hintergrund ausführen)';

  @override
  String get settingsBatteryAppLaunchAllowTermux =>
      'Einstellungen → Akku → App-Start → Termux im Hintergrund erlauben';

  @override
  String get settingsBatteryAppLaunch => 'Einstellungen → Akku → App-Start';

  @override
  String get turnOffOptimizeBatteryUsageFor =>
      '„Akkunutzung optimieren“ für Termux ausschalten';

  @override
  String get settingsAppsTermuxBattery =>
      'Einstellungen → Apps → Termux → Akku';

  @override
  String get chooseAllowBackgroundActivity =>
      '„Hintergrundaktivität zulassen“ wählen';

  @override
  String get settingsBattery => 'Einstellungen → Akku';

  @override
  String get samsung => 'Samsung';

  @override
  String get backgroundUsageLimitsNeverSleepingApps =>
      'Einschränkungen der Hintergrundnutzung → „Nie in Standby versetzte Apps“';

  @override
  String get addTermux => 'Termux hinzufügen';

  @override
  String get optionalTurnOffAutoOptimization =>
      '(Optional) „Automatische Optimierung“ ausschalten';

  @override
  String get setTermuxToAllow => 'Termux auf „Zulassen“ setzen';

  @override
  String get settingsBatteryHighPowerConsumption =>
      'Einstellungen → Akku → Hoher Stromverbrauch';

  @override
  String get autostartManagerEnableTermux =>
      'Autostart-Verwaltung → Termux aktivieren';

  @override
  String get chooseUnrestricted => '„Uneingeschränkt“ wählen';

  @override
  String get other => 'Sonstige';

  @override
  String get chooseUnrestrictedOrDonTOptimize =>
      '„Uneingeschränkt“ oder „Nicht optimieren“ wählen';

  @override
  String get theAndroid12PhantomProcessKiller =>
      '\nDer „Phantom Process Killer“ von Android 12+ beendet Termux-Prozesse.\n\nAbhilfe:\n\nWeg 1: Entwickleroptionen (empfohlen)\n1. Einstellungen → Über das Telefon → 7-mal auf „Build-Nummer“ tippen, um die Entwickleroptionen zu aktivieren\n2. Einstellungen → Entwickleroptionen → Einschränkungen für untergeordnete Prozesse deaktivieren\n\nWeg 2: ADB-Befehl (Computer nötig)\n\$ adb shell \"settings put global settings_enable_monitor_phantom_procs false\"\n\nWeg 3: Termux im Vordergrund halten\nBefehl termux-wake-lock ausführen\n';

  @override
  String get x11EnvironmentSetup => 'X11-Umgebung einrichten';

  @override
  String get step1InstallX11InTermux => 'Schritt 1: X11 in Termux installieren';

  @override
  String get runTheFollowingCommandsInThe =>
      'Führe im Termux-Terminal folgende Befehle aus:';

  @override
  String get step2InstallTheTermuxX11 =>
      'Schritt 2: App Termux:X11 installieren';

  @override
  String get downloadAndInstallTheTermuxX11 =>
      'Lade die Android-App Termux:X11 von GitHub herunter und installiere sie:';

  @override
  String get x11IsInstalledButTheService =>
      'X11 ist installiert, aber der Dienst läuft nicht';

  @override
  String get pleaseDoTheFollowing => 'Bitte so vorgehen:';

  @override
  String get openTheTermuxX11App => 'App Termux:X11 öffnen';

  @override
  String get runInTermux => 'In Termux ausführen:';

  @override
  String get returnToTheIdeAndRun =>
      'Zur IDE zurückkehren und erneut ausführen';

  @override
  String get tryStartingX11 => 'X11 starten';

  @override
  String get iHaveInstalledIt => 'Installiert';

  @override
  String get startingX11Service => 'X11-Dienst wird gestartet …';

  @override
  String get x11ServiceStarted => 'X11-Dienst gestartet!';

  @override
  String get startFailedPleaseOpenTheTermux =>
      'Start fehlgeschlagen. Bitte die App Termux:X11 manuell öffnen.';

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get sshConnectionFailed2 => 'SSH-Verbindung fehlgeschlagen';

  @override
  String get anUnknownConnectionErrorOccurredPlease =>
      'Ein unbekannter Verbindungsfehler ist aufgetreten. Versuche folgende Schritte:';

  @override
  String get authenticationFailed => 'Anmeldung fehlgeschlagen';

  @override
  String get termuxMayNotBeFullyConfigured =>
      'Termux ist möglicherweise nicht vollständig eingerichtet (z. B. Passwort-Anmeldung deaktiviert).\nVersuche die „Automatische Reparatur“ oder richte es manuell ein:';

  @override
  String get recommendedFixConfigurationAutomatically =>
      'Empfohlen: Konfiguration automatisch reparieren';

  @override
  String get theIdeWillAutomaticallyTryTo =>
      ' Die IDE versucht automatisch:\n • Passwort-Anmeldung in sshd_config zu aktivieren\n • das Passwort auf „termux“ zurückzusetzen\n • den SSH-Dienst neu zu starten';

  @override
  String get fixingSshConfigurationWatchForTermux =>
      'SSH-Konfiguration wird repariert … achte auf Berechtigungsanfragen von Termux';

  @override
  String get runAutoFix => 'Automatische Reparatur starten';

  @override
  String get orTroubleshootManually => 'Oder manuell prüfen:';

  @override
  String get checkUsername => 'Benutzernamen prüfen';

  @override
  String get runWhoamiInTermuxIfIt =>
      'In Termux whoami ausführen (weicht es vom erkannten Wert ab, unten eintragen)';

  @override
  String get connectionRefused => 'Verbindung abgelehnt';

  @override
  String get theTermuxSshServiceSshdMay =>
      'Der SSH-Dienst von Termux (sshd) läuft möglicherweise nicht.\nSo startest du ihn:';

  @override
  String get openTermux => 'Termux öffnen';

  @override
  String get tapTheButtonBelowToOpen =>
      'Tippe unten, um das Termux-Terminal zu öffnen';

  @override
  String get startSshd => 'SSHD starten';

  @override
  String get typeTheSshdCommandAndPress =>
      'Befehl sshd eingeben und Enter drücken';

  @override
  String get checkTheService => 'Dienst prüfen';

  @override
  String get ifTheCommandIsNotFound =>
      'Wird der Befehl nicht gefunden, mit pkg install openssh installieren';

  @override
  String get networkUnreachable => 'Netzwerk nicht erreichbar';

  @override
  String get cannotConnectToTermuxMakeSure =>
      'Keine Verbindung zu Termux. Stelle sicher, dass Termux im Hintergrund läuft.\nVersuche, Termux aufzuwecken:';

  @override
  String get tapTheButtonBelowAndMake =>
      'Tippe unten und stelle sicher, dass das Termux-Fenster geöffnet ist';

  @override
  String get preventSleep => 'Ruhezustand verhindern';

  @override
  String get tapAcquireWakelockInTheTermux =>
      'Tippe in der Termux-Benachrichtigung auf „Acquire wakelock“';

  @override
  String get ifThisIsYourFirstTime =>
      'Beim ersten Start oder wenn das nicht hilft, führe den vollständigen Reparaturbefehl aus:';

  @override
  String get runTheFullRepairCommand =>
      'Vollständigen Reparaturbefehl ausführen';

  @override
  String get copyAndPasteTheFollowingCommand =>
      'Kopiere folgenden Befehl und füge ihn ein (Passwort auf termux setzen):';

  @override
  String get commandCopied => 'Befehl kopiert';

  @override
  String get copyCommand => 'Befehl kopieren';

  @override
  String get permissionSetup => 'Berechtigungen einrichten';

  @override
  String get retryConnection2 => 'Verbindung erneut versuchen';

  @override
  String get enterUsernameManuallyOptional =>
      'Benutzername manuell eingeben (optional)';

  @override
  String get eGU0A1192 => 'z. B. u0_a1192';

  @override
  String usernameSavedRetryingConnection(Object username) {
    return 'Benutzername gespeichert: $username, Verbindung wird erneut versucht …';
  }

  @override
  String get saveAndRetry => 'Speichern und erneut versuchen';

  @override
  String get connectionOk => 'Verbindung in Ordnung';

  @override
  String get termuxNotInstalled2 => 'Termux nicht installiert';

  @override
  String get permissionDenied => 'Berechtigung verweigert';

  @override
  String get sshServiceNotRunning => 'SSH-Dienst läuft nicht';

  @override
  String get passwordAuthenticationFailed =>
      'Passwort-Anmeldung fehlgeschlagen';

  @override
  String get connectionTimedOut => 'Zeitüberschreitung der Verbindung';

  @override
  String get phantomProcessKillerProcessTerminated =>
      'Phantom Process Killer (Prozess beendet)';

  @override
  String get connectedToTheTermuxSshService =>
      'Mit dem SSH-Dienst von Termux verbunden.';

  @override
  String get theIdeNeedsTheTermuxApp =>
      'Die IDE braucht die App Termux. Bitte installiere Termux aus F-Droid.';

  @override
  String get termuxDoesNotAllowExternalApps =>
      'Termux erlaubt externen Apps keine Befehle. Diese Berechtigung muss in Termux aktiviert werden.';

  @override
  String get theSshServiceSshdIsNot =>
      'Der SSH-Dienst (sshd) läuft nicht in Termux. OpenSSH muss installiert und der Dienst gestartet werden.';

  @override
  String get theSshPasswordIsIncorrectThe =>
      'Das SSH-Passwort ist falsch. Die IDE nutzt „termux“ als Standardpasswort; setze das Passwort in Termux neu.';

  @override
  String get termuxMayBeAsleepOrNot =>
      'Termux schläft möglicherweise oder läuft nicht im Hintergrund. Öffne Termux und aktiviere den WakeLock.';

  @override
  String get theAndroid12PhantomProcessKiller2 =>
      'Der Phantom Process Killer von Android 12+ hat den Termux-Prozess beendet (Signal 9). Diese Funktion muss deaktiviert werden.';

  @override
  String get anUnexpectedErrorOccurredCheckThe =>
      'Ein unerwarteter Fehler ist aufgetreten. Prüfe die genaue Fehlermeldung oder nutze den vollständigen Reparaturbefehl.';

  @override
  String get pleaseInstallTermuxFromFDroid =>
      '# Bitte Termux aus F-Droid installieren';

  @override
  String get settingsDeveloperOptionsDisableChildProcess =>
      '# Einstellungen → Entwickleroptionen → Einschränkungen für untergeordnete Prozesse deaktivieren';

  @override
  String get search3 => 'SUCHE';

  @override
  String get includeExcludeFilter => 'Filter einschließen/ausschließen';

  @override
  String get searchInFiles => 'In Dateien suchen …';

  @override
  String get matchCaseCaseSensitive => 'Groß-/Kleinschreibung beachten';

  @override
  String get matchWholeWord => 'Nur ganzes Wort';

  @override
  String get useRegularExpression => 'Regulären Ausdruck verwenden';

  @override
  String get filesToIncludeEGDart => 'einzuschließende Dateien (z. B. *.dart)';

  @override
  String get filesToExcludeEGG => 'auszuschließende Dateien (z. B. *.g.dart)';

  @override
  String get typeToSearchInFiles => 'Tippen, um in Dateien zu suchen';

  @override
  String get noResultsFound => 'Keine Treffer';

  @override
  String get noCommitHistoryFound => 'Kein Commit-Verlauf vorhanden';

  @override
  String get copyHash => 'Hash kopieren';

  @override
  String get viewDiff => 'Diff anzeigen';

  @override
  String get checkout => 'Auschecken';

  @override
  String copiedHash(Object shortHash) {
    return 'Hash kopiert: $shortHash';
  }

  @override
  String get noProjectSelected => 'Kein Projekt ausgewählt';

  @override
  String get openAProjectToSeeGit =>
      'Öffne ein Projekt, um den Git-Status zu sehen';

  @override
  String get localBranches => 'LOKALE BRANCHES';

  @override
  String get remoteBranches => 'REMOTE-BRANCHES';

  @override
  String get newBranch => 'Neuer Branch …';

  @override
  String get pull => 'Pull';

  @override
  String get push => 'Push';

  @override
  String get changes => 'ÄNDERUNGEN';

  @override
  String get history => 'VERLAUF';

  @override
  String get pulling => 'Pull läuft …';

  @override
  String pulled(Object stdout) {
    return 'Pull abgeschlossen: $stdout';
  }

  @override
  String pullFailed(Object stderr) {
    return 'Pull fehlgeschlagen: $stderr';
  }

  @override
  String get pushing => 'Push läuft …';

  @override
  String get pushSuccessful => 'Push erfolgreich';

  @override
  String pushFailed(Object stderr) {
    return 'Push fehlgeschlagen: $stderr';
  }

  @override
  String switchingTo(Object branch) {
    return 'Wechsel zu $branch …';
  }

  @override
  String nowOn(Object branch) {
    return 'Jetzt auf $branch';
  }

  @override
  String checkoutFailed(Object stderr) {
    return 'Auschecken fehlgeschlagen: $stderr';
  }

  @override
  String get createNewBranch => 'Neuen Branch anlegen';

  @override
  String get branchName => 'Branch-Name';

  @override
  String get eGFeatureNewFeature => 'z. B. feature/new-feature';

  @override
  String creatingBranch(Object name) {
    return 'Branch $name wird angelegt …';
  }

  @override
  String nowOnBranch(Object name) {
    return 'Jetzt auf Branch $name';
  }

  @override
  String createFailed(Object stderr) {
    return 'Anlegen fehlgeschlagen: $stderr';
  }

  @override
  String get noChangesDetected => 'Keine Änderungen';

  @override
  String get initializeRepo => 'Repository initialisieren';

  @override
  String get initGitRepo => 'Git-Repository initialisieren?';

  @override
  String get initializeANewGitRepositoryIn =>
      'In diesem Ordner ein neues Git-Repository anlegen?';

  @override
  String get yes => 'Ja';

  @override
  String get discardChanges => 'Änderungen verwerfen';

  @override
  String areYouSureYouWantTo2(Object path) {
    return 'Änderungen in $path wirklich verwerfen?';
  }

  @override
  String get discard => 'Verwerfen';

  @override
  String get messageCtrlEnterToCommit => 'Nachricht (Strg+Enter zum Committen)';

  @override
  String get commit => 'Commit';

  @override
  String get noStagedChanges => 'Keine vorgemerkten Änderungen';

  @override
  String get commitSuccessful => 'Commit erfolgreich';

  @override
  String get commitFailed => 'Commit fehlgeschlagen';

  @override
  String commitError(Object error) {
    return 'Commit-Fehler: $error';
  }

  @override
  String get httpsGithubComUserRepoGit => 'https://github.com/user/repo.git';

  @override
  String get repositoryUrl => 'Repository-URL';

  @override
  String willCloneTo(Object currentDirectoryProvider) {
    return 'Ziel: $currentDirectoryProvider';
  }

  @override
  String get cloningRepository => 'Repository wird geklont …';

  @override
  String clonedTo(Object clonedPath) {
    return 'Geklont nach $clonedPath';
  }

  @override
  String get clone => 'Klonen';

  @override
  String get fontSize => 'Schriftgröße';

  @override
  String get appTheme => 'App-Design';

  @override
  String get editorTheme => 'Editor-Design';

  @override
  String get keyboardShortcuts2 => 'Tastenkürzel';

  @override
  String get developerTools => 'Entwicklerwerkzeuge';

  @override
  String get termuxDiagnostics => 'Termux-Diagnose';

  @override
  String get testAllTermuxInteractions => 'Alle Termux-Funktionen testen';

  @override
  String get about => 'Über';

  @override
  String get saveFile2 => 'Datei speichern';

  @override
  String get file => 'Datei';

  @override
  String get quickOpenFile => 'Datei schnell öffnen';

  @override
  String get closeTab => 'Tab schließen';

  @override
  String get newTerminal => 'Neues Terminal';

  @override
  String get find => 'Suchen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get searchProject => 'Projekt durchsuchen';

  @override
  String get findAndReplace => 'Suchen und ersetzen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get redo => 'Wiederholen';

  @override
  String get formatDocument2 => 'Dokument formatieren';

  @override
  String get commandPalette2 => 'Befehlspalette';

  @override
  String get navigation => 'Navigation';

  @override
  String get toggleSidebar => 'Seitenleiste ein-/ausblenden';

  @override
  String get goToDefinition2 => 'Zur Definition springen';

  @override
  String get findReferences2 => 'Verwendungen suchen';

  @override
  String get runProject2 => 'Projekt ausführen';

  @override
  String get debugBuild => 'Debuggen & Bauen';

  @override
  String get toggleBreakpoint => 'Haltepunkt umschalten';

  @override
  String get cancelClose => 'Abbrechen / Schließen';

  @override
  String get searchShortcuts => 'Tastenkürzel suchen …';

  @override
  String get noMatchingShortcutsFound => 'Keine passenden Tastenkürzel';

  @override
  String get projectHealth2 => 'PROJEKTZUSTAND';

  @override
  String get refreshAnalysis => 'Analyse aktualisieren';

  @override
  String get openAProjectToSeeAnalysis =>
      'Öffne ein Projekt, um die Analyse zu sehen';

  @override
  String get complexFilesRefactorCandidates =>
      'Komplexe Dateien (Kandidaten fürs Refactoring)';

  @override
  String get maintainabilityScore => 'Wartbarkeitswert';

  @override
  String lines(Object loc) {
    return '$loc Zeilen';
  }

  @override
  String get establishingSshConnection => 'SSH-Verbindung wird aufgebaut …\n';

  @override
  String sshConnectionFailedCannotContinueInstalling(
      Object installLog, Object error) {
    return '${installLog}SSH-Verbindung fehlgeschlagen: $error\nX11-Installation kann nicht fortgesetzt werden.\n';
  }

  @override
  String get installingTheX11GraphicalEnvironmentThis =>
      'X11-Grafikumgebung wird installiert …\nDabei werden mehrere Pakete installiert, bitte warten.\n\n';

  @override
  String enablingTheX11Repository(Object installLog) {
    return '${installLog}X11-Repository wird aktiviert …\n';
  }

  @override
  String checkingAndRepairingPackageDependenciesApt(Object installLog) {
    return '${installLog}Paketabhängigkeiten werden geprüft und repariert (apt --fix-broken) …\n';
  }

  @override
  String installingTermuxX11NightlyAndPulseaudio(Object installLog) {
    return '${installLog}termux-x11-nightly und pulseaudio werden installiert …\n';
  }

  @override
  String installationFailed2(Object stderr) {
    return 'Installation fehlgeschlagen: $stderr';
  }

  @override
  String settingEnvironmentVariablesBashrc(Object installLog) {
    return '${installLog}Umgebungsvariablen werden gesetzt (.bashrc) …\n';
  }

  @override
  String addedDisplayAndTmpdirSettingsTo(Object installLog) {
    return '${installLog}DISPLAY und TMPDIR in .bashrc eingetragen\n';
  }

  @override
  String environmentVariablesAlreadyExistSkipping(Object installLog) {
    return '${installLog}Umgebungsvariablen sind bereits gesetzt, übersprungen.\n';
  }

  @override
  String x11InstallationCompleteRememberToInstall(Object installLog) {
    return '${installLog}X11-Installation abgeschlossen!\nDenk daran, die Android-App Termux:X11 zu installieren.\n';
  }

  @override
  String x11InstallationError(Object installLog, Object error) {
    return '${installLog}Fehler bei der X11-Installation: $error\n';
  }

  @override
  String sshConnectionFailedTryingToInstall(Object installLog, Object error) {
    return '${installLog}SSH-Verbindung fehlgeschlagen: $error\nInstallation über die Bridge wird versucht …\n';
  }

  @override
  String get initializingInstallerPleaseDoNotClose =>
      'Installation wird vorbereitet …\nBitte die App nicht schließen.\n\n';

  @override
  String downloadingInstallScript(Object installLog) {
    return '${installLog}Installationsskript wird heruntergeladen …\n';
  }

  @override
  String downloadFailedCode(
      Object exitCode, Object stderr, Object downloadResult) {
    return 'Download fehlgeschlagen (Code $exitCode): $stderr\n$downloadResult';
  }

  @override
  String downloadCompleteSettingExecutePermission(Object installLog) {
    return '${installLog}Download abgeschlossen, Ausführungsrecht wird gesetzt …\n';
  }

  @override
  String repairingDependenciesAndInstallingTermuxTools(Object installLog) {
    return '${installLog}Abhängigkeiten werden repariert und termux-tools installiert …\n';
  }

  @override
  String runningInstallScriptThisMayTake(Object installLog) {
    return '${installLog}Installationsskript läuft …\nDas kann 5–10 Minuten dauern.\n';
  }

  @override
  String initializingInstallerPleaseDoNotClose2(Object logResult) {
    return 'Installation wird vorbereitet …\nBitte die App nicht schließen.\n\nInstallationsskript wird heruntergeladen …\nDownload abgeschlossen, Ausführungsrecht wird gesetzt …\nInstallationsskript läuft …\nDas kann 5–10 Minuten dauern.\n$logResult';
  }

  @override
  String fixingExecutablePathsShebangsOfFlutter(Object installLog) {
    return '${installLog}Pfade der Programme (Shebangs) von Flutter und SDK werden repariert …\n';
  }

  @override
  String installScriptFinishedFlutterIsReady(Object installLog) {
    return '${installLog}Installationsskript beendet, Flutter ist bereit.\n';
  }

  @override
  String installScriptFinishedButTheFlutter(Object installLog) {
    return '${installLog}Installationsskript beendet, aber der Befehl flutter wurde nicht gefunden.\nDetails im Protokoll oben.\n';
  }

  @override
  String errorDuringInstallation(Object installLog, Object error) {
    return '${installLog}Fehler bei der Installation: $error\n';
  }

  @override
  String startingInstallScriptFallbackSwitchTo(Object installLog) {
    return '${installLog}Installationsskript wird gestartet (Ausweichweg) …\nWechsle zu Termux, um den Fortschritt zu sehen\n';
  }

  @override
  String installCommandSentToTermuxCheck(Object installLog) {
    return '${installLog}Installationsbefehl an Termux gesendet\nVerfolge den Fortschritt in der App Termux\n';
  }

  @override
  String sendingFailed(Object installLog, Object error) {
    return '${installLog}Senden fehlgeschlagen: $error\n';
  }

  @override
  String sshConnectionFailedPleaseCheckThe(Object installLog, Object error) {
    return '${installLog}SSH-Verbindung fehlgeschlagen: $error\nBitte zuerst die Verbindungseinstellungen prüfen.\n';
  }

  @override
  String get updatingSystemPackagesAndInstallingGit =>
      'Systempakete werden aktualisiert und Git installiert …\nDas kann einige Minuten dauern, bitte nicht schließen.\n\n';

  @override
  String runningPkgUpgradeYPkgInstall(Object installLog) {
    return '${installLog}Ausführung: pkg upgrade -y && pkg install git curl wget\n(Überschreiben von Konfigurationsdateien wird automatisch abgelehnt, Standard bleibt)\n\n';
  }

  @override
  String installationSuccessfulGitIsReadyThe(Object installLog) {
    return '${installLog}Installation erfolgreich!\nGit ist bereit.\nDas System wurde aktualisiert.\n';
  }

  @override
  String installationFailedCode(
      Object installLog, Object exitCode, Object stderr, Object stdout) {
    return '${installLog}Installation fehlgeschlagen (Code $exitCode):\n$stderr\n$stdout\n';
  }

  @override
  String anErrorOccurred2(Object installLog, Object error) {
    return '${installLog}Ein Fehler ist aufgetreten: $error\n';
  }

  @override
  String get configuringTermuxPermissionsPleaseDoNot =>
      'Termux-Berechtigungen werden eingerichtet …\nBitte die App nicht schließen.\n\n';

  @override
  String tryingToConnect(Object installLog) {
    return '${installLog}Verbindung wird versucht …\n';
  }

  @override
  String sshConnectionFailedCannotConfigureAutomatically(Object installLog) {
    return '${installLog}SSH-Verbindung fehlgeschlagen, automatische Einrichtung nicht möglich.\nBitte den Befehl manuell ausführen.\n';
  }

  @override
  String sshConnectedWritingConfigFile(Object installLog) {
    return '${installLog}SSH verbunden, Konfigurationsdatei wird geschrieben …\n';
  }

  @override
  String configurationSuccessfulAllowExternalAppsIs(Object installLog) {
    return '${installLog}Einrichtung erfolgreich!\nallow-external-apps ist aktiviert.\nEinstellungen neu geladen.\n';
  }

  @override
  String configurationFailedCode(
      Object installLog, Object exitCode, Object stderr, Object stdout) {
    return '${installLog}Einrichtung fehlgeschlagen (Code $exitCode):\n$stderr\n$stdout\n';
  }

  @override
  String get verifyingTermuxConnectionPermission =>
      'Verbindungsberechtigung für Termux wird geprüft …\n';

  @override
  String connectionVerifiedPermissionsAreSetCorrectly(Object installLog) {
    return '$installLog✅ Verbindung bestätigt!\nBerechtigungen sind korrekt gesetzt.\n';
  }

  @override
  String verificationFailedMakeSureYouRan(Object installLog) {
    return '$installLog❌ Prüfung fehlgeschlagen.\nStelle sicher, dass du den Befehl manuell ausgeführt und die Berechtigung erteilt hast.\n';
  }

  @override
  String anErrorOccurredPermissionMayHave(Object installLog) {
    return '$installLog❌ Ein Fehler ist aufgetreten (Berechtigung evtl. verweigert):\nPrüfe, ob die App in den Android-Einstellungen die Berechtigung „Befehle ausführen“ hat.\n';
  }

  @override
  String get connect => 'Verbinden';

  @override
  String get authenticate => 'Anmelden';

  @override
  String get getTerminal => 'Terminal öffnen';

  @override
  String get connected => '✓ Verbunden';

  @override
  String get connectionFailed => 'Verbindung fehlgeschlagen';

  @override
  String get openingSocketConnection => 'Socket-Verbindung wird aufgebaut …';

  @override
  String get verifyingSshCredentials => 'SSH-Zugangsdaten werden geprüft …';

  @override
  String get openingTerminalShell => 'Terminal-Shell wird geöffnet …';

  @override
  String get incompatibleTermuxVersion => 'Inkompatible Termux-Version';

  @override
  String get googlePlayVersionDetectedThisVersion =>
      'Google-Play-Version erkannt. Diese Version wird nicht mehr gepflegt und unterstützt keine externen Befehle.\nBitte deinstallieren und die Version von GitHub oder F-Droid nutzen.';

  @override
  String get downloadLatestGithub => 'Neueste Version laden (GitHub)';

  @override
  String get termuxInstalled => 'Termux installiert';

  @override
  String get termuxAppDetected => 'App Termux erkannt';

  @override
  String get pleaseInstallTheTermuxAppFirst =>
      'Bitte zuerst die App Termux installieren (Version von GitHub oder F-Droid empfohlen)';

  @override
  String get runCommandPermission => 'Berechtigung RUN_COMMAND';

  @override
  String get runCommandPermissionGranted =>
      'Berechtigung zum Ausführen von Befehlen erteilt';

  @override
  String get youMustGrantTheRunCommands =>
      'Die Berechtigung „Befehle ausführen“ muss manuell erteilt werden (App-Info → Berechtigungen → Mehr)';

  @override
  String get checkAgain => 'Erneut prüfen';

  @override
  String get externalAppsMayRunCommands =>
      'Externe Apps dürfen Befehle ausführen';

  @override
  String get permissionDetectedButTermuxRefusesTo =>
      'Berechtigung erkannt, aber Termux verweigert die Ausführung. Führe den Befehl aus und tippe dann auf „Erneut prüfen“';

  @override
  String get grantTheRunCommandPermissionAbove =>
      'Erteile zuerst oben die Berechtigung RUN_COMMAND';

  @override
  String get copyAndOpenTermux => 'Kopieren und Termux öffnen';

  @override
  String get copiedOpeningTermux => 'Kopiert! Termux wird geöffnet …';

  @override
  String get drawOverAppsPermission =>
      'Berechtigung „Über anderen Apps einblenden“';

  @override
  String get overlayPermissionGranted => 'Overlay-Berechtigung erteilt';

  @override
  String get android10NeedsThisPermissionTo =>
      'Android 10+ braucht diese Berechtigung, um das Terminal automatisch im Vordergrund zu starten';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get termuxEnvironmentVariables => 'Termux-Umgebungsvariablen';

  @override
  String get prefixIsSetCorrectly => 'PREFIX ist korrekt gesetzt';

  @override
  String get cannotAccessPrefixUsrBin => 'Kein Zugriff auf \$PREFIX/usr/bin';

  @override
  String get fix => 'Reparieren';

  @override
  String get sshServiceStatus => 'Status des SSH-Dienstes';

  @override
  String get sshdIsRunningPort8022 => 'sshd läuft (Port 8022)';

  @override
  String get sshdServiceNotDetected => 'sshd-Dienst nicht erkannt';

  @override
  String get start => 'Starten';

  @override
  String batteryOptimization(Object oem) {
    return 'Akkuoptimierung ($oem)';
  }

  @override
  String get batteryOptimizationExemption => 'Ausnahme von der Akkuoptimierung';

  @override
  String deviceDetectedTurnOffTheBattery(Object oem) {
    return '$oem-Gerät erkannt. Schalte die Akku-Einschränkungen manuell aus, damit Termux nicht getrennt wird';
  }

  @override
  String get exemptingTermuxFromBatteryOptimizationIs =>
      'Empfohlen: Termux von der Akkuoptimierung ausnehmen, damit das System den Dienst nicht beendet';

  @override
  String setupGuide(Object vendor) {
    return 'Anleitung für $vendor';
  }

  @override
  String get followTheseStepsToKeepThe =>
      'So verhinderst du, dass das System Hintergrund-Apps beendet:';

  @override
  String settingsPath(Object settingsPath) {
    return 'Einstellungspfad: $settingsPath';
  }

  @override
  String get guideCopied => 'Anleitung kopiert';

  @override
  String get copyGuide => 'Anleitung kopieren';

  @override
  String get openBatterySettings => 'Akkueinstellungen öffnen';

  @override
  String get cannotOpenTheBrowserTheGithub =>
      'Browser lässt sich nicht öffnen, der GitHub-Downloadlink wurde kopiert';

  @override
  String get termuxEnvironmentProblem => 'Problem mit der Termux-Umgebung';

  @override
  String get cannotAccessPrefixUsrBin2 =>
      'Kein Zugriff auf \$PREFIX/usr/bin.\n\n';

  @override
  String get thisMayBeBecauseTermuxIs =>
      'Möglicherweise ist Termux nicht korrekt installiert oder die Speicherberechtigung fehlt.\n\n';

  @override
  String get tryReinstallingTermuxOrRunningTermux =>
      'Installiere Termux neu oder führe termux-setup-storage aus.';

  @override
  String get fixCommandCopied => 'Reparaturbefehl kopiert';

  @override
  String get copyFixCommandTermuxSetupStorage =>
      'Reparaturbefehl kopieren (termux-setup-storage)';

  @override
  String get tryingToStartTheSshService => 'SSH-Dienst wird gestartet …';

  @override
  String get environmentCheck => 'Umgebungsprüfung';

  @override
  String get checkingTheTermuxEnvironment => 'Termux-Umgebung wird geprüft …';

  @override
  String get continueSetup => 'Einrichtung fortsetzen';

  @override
  String get copied => 'Kopiert';

  @override
  String get afterwardsComeBackHereAndTap =>
      'Komm danach hierher zurück und tippe auf „Verbindung erneut versuchen“';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get detectedSshUsername => 'Erkannter SSH-Benutzername';

  @override
  String get cannotDetectUsernameAutomatically =>
      'Benutzername kann nicht automatisch erkannt werden';

  @override
  String uid(Object uid) {
    return 'UID: $uid';
  }

  @override
  String get pleaseEnterItManually => 'Bitte manuell eingeben';

  @override
  String get change => 'Ändern';

  @override
  String get ifTheConnectionFailsRunWhoami =>
      '💡 Schlägt die Verbindung fehl, prüfe den Benutzernamen mit whoami in Termux';

  @override
  String get setSshUsername => 'SSH-Benutzername festlegen';

  @override
  String get enterTheUsernameThatWhoamiShows =>
      'Gib den Benutzernamen ein, den whoami in Termux anzeigt:';

  @override
  String usernameSaved(Object username) {
    return 'Benutzername gespeichert: $username';
  }

  @override
  String get settingUpPermissions => 'Berechtigungen werden eingerichtet …';

  @override
  String get allowExternalApps => 'Externe Apps erlauben';

  @override
  String get soTheIdeCanRunCommands =>
      'Damit die IDE Befehle in Termux ausführen kann,\nmuss in Termux der Zugriff externer Apps aktiviert sein.';

  @override
  String get runTheFollowingCommandInTermux =>
      'Führe in Termux folgenden Befehl aus:';

  @override
  String get tipThisPermissionCanOnlyBe =>
      '💡 Hinweis: Diese Berechtigung lässt sich nur manuell setzen.\nDanach mit dem nächsten Schritt weitermachen.';

  @override
  String get testConnectionTapWhenDone =>
      'Verbindung testen (nach der Einrichtung tippen)';

  @override
  String get commandCopiedToClipboard => 'Befehl in die Zwischenablage kopiert';

  @override
  String get copyCommandAndOpenTermux => 'Befehl kopieren und Termux öffnen';

  @override
  String get iMDoneContinue => 'Erledigt, weiter';

  @override
  String get repairingEnvironmentAndInstallingDependencies =>
      'Umgebung wird repariert und Abhängigkeiten installiert …';

  @override
  String get dependencyCheck => 'Abhängigkeiten prüfen';

  @override
  String get toMakeSureTheIdeWorks =>
      'Damit die IDE funktioniert, werden folgende Komponenten geprüft und installiert:\n\n• Git (Versionsverwaltung)\n• Compiler (Clang, CMake, Ninja)\n• GUI-Bibliotheken (GTK3)\n• Aktualisierung der Systempakete (pkg upgrade)';

  @override
  String get gitIsInstalledAndTheEnvironment =>
      'Git ist installiert, die Umgebung ist in Ordnung';

  @override
  String get nextStep => 'Nächster Schritt';

  @override
  String get gitIsMissingOrDependenciesAre =>
      'Git fehlt oder Abhängigkeiten sind nicht erfüllt';

  @override
  String get fixEnvironmentWithOneTapRecommended =>
      'Umgebung mit einem Tipp reparieren (empfohlen)';

  @override
  String get skipNotRecommended => 'Überspringen (nicht empfohlen)';

  @override
  String get termuxNotDetected => 'Termux nicht erkannt';

  @override
  String get thisAppNeedsTheTermuxEnvironment =>
      'Diese App braucht die Termux-Umgebung.\nBitte zuerst Termux installieren (Version aus F-Droid empfohlen).';

  @override
  String get downloadFromFDroid => 'Aus F-Droid laden';

  @override
  String get iHaveInstalledItContinue => 'Installiert, weiter';

  @override
  String get graphicalInterfaceX11Setup =>
      'Grafische Oberfläche (X11) einrichten';

  @override
  String get toDisplayTheScreensOfFlutter =>
      'Um Flutter-Apps anzuzeigen,\nmuss der X11-Displayserver installiert sein.';

  @override
  String get n1RequiredPackages => '1. Benötigte Pakete';

  @override
  String get installX11WithOneTapAuto =>
      'X11 mit einem Tipp installieren (automatische Reparatur)';

  @override
  String get n2InstallTheTermuxX11App => '2. App Termux:X11 installieren';

  @override
  String get downloadAndInstallTheCompanionAndroid =>
      'Lade die zugehörige Android-App herunter und installiere sie:';

  @override
  String get downloadFromGithub => 'Von GitHub laden';

  @override
  String get skipCommandLineOnly => 'Überspringen (nur Kommandozeile)';

  @override
  String get iMDoneNext => 'Erledigt, weiter';

  @override
  String get welcomeToTermuxFlutterIde => 'Willkommen bei Termux Flutter IDE';

  @override
  String get thisWizardHelpsYouSetUp =>
      'Dieser Assistent richtet eine Flutter-Entwicklungsumgebung in Termux ein.\nWir prüfen die SSH-Verbindung und installieren die nötigen Werkzeuge.';

  @override
  String get sshConnected2 => 'SSH verbunden';

  @override
  String get notConnectedToTermuxYet => 'Noch nicht mit Termux verbunden';

  @override
  String get n1RunTheCommandInTermux =>
      '1. Befehl in Termux ausführen (Port: 8022)';

  @override
  String get noteIfYouSetItUp =>
      'Hinweis: Bei manueller Einrichtung das Passwort auf termux setzen';

  @override
  String get startAutomaticSetup => 'Automatische Einrichtung starten';

  @override
  String get theIdeWillTryToSet =>
      'Die IDE versucht, die SSH-Umgebung von Termux im Hintergrund einzurichten.';

  @override
  String get watchTheNotificationBarAndAllow =>
      'Achte auf die Benachrichtigungsleiste und erlaube Berechtigungsanfragen von Termux.';

  @override
  String get startSetup => 'Einrichtung starten';

  @override
  String get connected2 => 'Verbunden!';

  @override
  String get theSshEnvironmentIsSetUp =>
      'Die SSH-Umgebung ist eingerichtet, du kannst weitermachen.';

  @override
  String get great => 'Super';

  @override
  String get settingUp => 'Wird eingerichtet …';

  @override
  String get n2TryAutomaticSshSetup =>
      '2. Automatische SSH-Einrichtung versuchen';

  @override
  String get havingTroublePermissionsAndPassword =>
      'Probleme? (Berechtigungen und Passwort)';

  @override
  String get ifAutomaticSshSetupDoesNothing =>
      'Wenn „Automatische SSH-Einrichtung“ nichts tut:';

  @override
  String get makeSureYouRanTheCommand =>
      'Stelle sicher, dass du im Schritt „Berechtigungen einrichten“ den Befehl ausgeführt und „Allow external apps“ aktiviert hast, sonst kann die IDE Termux nicht steuern.';

  @override
  String get ifYouSeeADisplayOver =>
      'Bei der Fehlermeldung „Display over other apps“:';

  @override
  String get grantOverlayPermission => 'Overlay-Berechtigung erteilen';

  @override
  String get manualSetupReminder => 'Hinweis zur manuellen Einrichtung:';

  @override
  String get ifAutomaticSetupFailsRunPasswd =>
      'Schlägt die automatische Einrichtung fehl, führe in Termux passwd aus, setze das Passwort auf termux und starte den Dienst mit sshd.';

  @override
  String get flutterInstalled => 'Flutter installiert';

  @override
  String get yourDevelopmentEnvironmentIsReady =>
      'Deine Entwicklungsumgebung ist bereit!';

  @override
  String get installingFlutter => 'Flutter wird installiert …';

  @override
  String get installationMayTake1020Minutes =>
      'Die Installation kann 10–20 Minuten dauern\nAchte auf eine stabile Netzwerkverbindung und lass Termux im Vordergrund';

  @override
  String get iFinishedInstallingInTermuxCheck =>
      'Installation in Termux abgeschlossen, jetzt prüfen';

  @override
  String get installFlutterSdk => 'Flutter SDK installieren';

  @override
  String get tapTheButtonBelowToInstall =>
      'Tippe unten, um die Flutter-Entwicklungsumgebung automatisch zu installieren\n(mit dem Skript termux-flutter-wsl)';

  @override
  String get installationStartedCheckTheTermuxApp =>
      'Installation gestartet, sieh in der App Termux nach';

  @override
  String get installFlutterWithOneTap => 'Flutter mit einem Tipp installieren';

  @override
  String get alreadyInstalledSkip => 'Bereits installiert (überspringen)';

  @override
  String get advancedManualInstallation => 'Erweitert: manuelle Installation';

  @override
  String get runTheFollowingCommandsInTermux =>
      'Führe in Termux folgende Befehle aus:';

  @override
  String get setupComplete => 'Einrichtung abgeschlossen!';

  @override
  String get youCanNowStartDevelopingApps =>
      'Du kannst jetzt mit Termux Flutter IDE Apps entwickeln.';

  @override
  String get iVeEnabledItNext => 'Aktiviert, weiter';

  @override
  String get next2 => 'Weiter';

  @override
  String get skipUseBridge => 'Überspringen (Bridge nutzen)';

  @override
  String get startCoding => 'Loslegen';

  @override
  String get noConfigurations => 'Keine Konfigurationen';

  @override
  String failedToOpenConfig(Object error) {
    return 'Konfiguration konnte nicht geöffnet werden: $error';
  }

  @override
  String get editConfigurations => 'Konfigurationen bearbeiten';

  @override
  String get adbWirelessConnect => 'ADB drahtlos verbinden';

  @override
  String get enterIpPortEG192 => 'IP:Port eingeben (z. B. 192.168.1.5:5555)';

  @override
  String get ipPort => 'IP:Port';

  @override
  String get adbConnect => 'ADB verbinden';

  @override
  String get hotReloadR => 'Hot Reload (r)';

  @override
  String get hotRestartR => 'Hot Restart (R)';

  @override
  String get debugConsole => 'Debug-Konsole';

  @override
  String get filter => 'Filter';

  @override
  String get clearConsole => 'Konsole leeren';

  @override
  String get pleaseOpenAFlutterProjectFirst =>
      'Bitte zuerst ein Flutter-Projekt öffnen';

  @override
  String get bridgeConnectionFailed => 'Bridge-Verbindung fehlgeschlagen';

  @override
  String bridgeConnectionFailed2(Object error) {
    return 'Bridge-Verbindung fehlgeschlagen: $error';
  }

  @override
  String get thisFolderIsNotAValid =>
      'Dieser Ordner ist kein gültiges Flutter-Projekt';

  @override
  String get pleaseInstallTheTermuxX11App =>
      'Bitte zuerst die App Termux:X11 installieren (siehe Einrichtungsassistent)';

  @override
  String runError(Object error) {
    return 'Fehler beim Ausführen: $error';
  }

  @override
  String get flutterBuildApkFailed => 'flutter build apk fehlgeschlagen';

  @override
  String get termuxX11Required => 'Termux:X11 erforderlich';

  @override
  String get termuxCannotShowGraphicalInterfacesBy =>
      'Termux kann selbst keine grafischen Oberflächen zeigen; dafür braucht es Termux:X11 auf Android.';

  @override
  String get termuxX11IsNotInstalledOn =>
      'Termux:X11 ist auf deinem Gerät nicht installiert.';

  @override
  String get download => 'Herunterladen';

  @override
  String get installedRetry => 'Installiert (erneut versuchen)';

  @override
  String get hotReload => 'Hot Reload';

  @override
  String get restart => 'Neustart';

  @override
  String get stopQ => 'Stopp (q)';

  @override
  String get connecting2 => 'Verbinden …';

  @override
  String get running3 => 'Läuft';

  @override
  String get stopped => 'Gestoppt';

  @override
  String get error3 => 'Fehler';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get oemPathXiaomiApps =>
      'Einstellungen → App-Einstellungen → Apps verwalten → Termux';

  @override
  String get oemPathHuaweiAppLaunch => 'Einstellungen → Apps → App-Start';

  @override
  String get oemPathOppoBattery =>
      'Einstellungen → Akku → Weitere Akkueinstellungen';

  @override
  String get oemPathSamsungBattery =>
      'Einstellungen → Akku und Gerätewartung → Akku';

  @override
  String get oemPathVivoHighPower =>
      'Einstellungen → Weitere Einstellungen → Apps → Hoher Stromverbrauch';

  @override
  String get oemPathAsusPowerMaster => 'Einstellungen → Akku → PowerMaster';

  @override
  String get oemPathAppsTermuxBattery => 'Einstellungen → Apps → Termux → Akku';
}
