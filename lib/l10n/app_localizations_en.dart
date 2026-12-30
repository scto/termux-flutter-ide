// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Termux Flutter IDE';

  @override
  String get quickFix => 'Quick Fix';

  @override
  String get noQuickFixesAvailable => 'No quick fixes available';

  @override
  String get searchSymbolsClassFunction => 'Search symbols: class, function...';

  @override
  String get keyboardShortcuts => 'Keyboard Shortcuts';

  @override
  String get recentFiles => 'Recent Files';

  @override
  String get clear => 'Clear';

  @override
  String error(Object error) {
    return 'Error: $error';
  }

  @override
  String get noRecentFiles => 'No recent files';

  @override
  String get addDependency => 'Add Dependency';

  @override
  String get searchPackagesOnPubDev => 'Search packages on pub.dev...';

  @override
  String get toggleReplace => 'Toggle Replace';

  @override
  String get search => 'Search...';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get matchCase => 'Match case';

  @override
  String get wholeWord => 'Whole word';

  @override
  String get regularExpression => 'Regular expression';

  @override
  String get close => 'Close';

  @override
  String get replace => 'Replace...';

  @override
  String get replace2 => 'Replace';

  @override
  String get replaceAll => 'Replace all';

  @override
  String get typeACommand => 'Type a command...';

  @override
  String get flutterIsNotInstalled => 'Flutter is not installed';

  @override
  String get toCreateAFlutterProjectInstall =>
      'To create a Flutter project, install the Flutter SDK in Termux first.';

  @override
  String get later => 'Later';

  @override
  String get runTheInstallCommandInTermux =>
      'Run the install command in Termux';

  @override
  String get manualInstall => 'Manual install';

  @override
  String get installNow => 'Install now';

  @override
  String get codeActions => 'Code Actions';

  @override
  String get noActionsAvailable => 'No actions available';

  @override
  String get moveCursorToALineWith =>
      'Move cursor to a line with issues to see suggestions';

  @override
  String get failedToLoadActions => 'Failed to load actions';

  @override
  String applying(Object title) {
    return 'Applying: $title';
  }

  @override
  String get actionAppliedSuccessfully => '✓ Action applied successfully';

  @override
  String failedToApplyAction(Object error) {
    return 'Failed to apply action: $error';
  }

  @override
  String get quickInfo => 'Quick Info';

  @override
  String get noHoverInformationAvailable => 'No hover information available';

  @override
  String get projectHealth => 'Project Health';

  @override
  String get explorer => 'Explorer';

  @override
  String get search2 => 'Search';

  @override
  String get sourceControl => 'Source Control';

  @override
  String get runAndDebug => 'Run and Debug';

  @override
  String get commandPalette => 'Command Palette';

  @override
  String get aiAssistant => 'AI Assistant';

  @override
  String get settings => 'Settings';

  @override
  String get cut => 'Cut';

  @override
  String get copy => 'Copy';

  @override
  String get paste => 'Paste';

  @override
  String get selectAll => 'Select all';

  @override
  String get format => 'Format';

  @override
  String get variables => 'VARIABLES';

  @override
  String get watch => 'WATCH';

  @override
  String get callStack => 'CALL STACK';

  @override
  String get breakpoints => 'BREAKPOINTS';

  @override
  String get stepOver => 'Step Over';

  @override
  String get stepInto => 'Step Into';

  @override
  String get stepOut => 'Step Out';

  @override
  String get stop => 'Stop';

  @override
  String get noVariables => 'No variables';

  @override
  String get noCallStack => 'No call stack';

  @override
  String get noBreakpoints => 'No breakpoints';

  @override
  String line(Object line) {
    return 'Line $line';
  }

  @override
  String condition(Object condition) {
    return 'Condition: $condition';
  }

  @override
  String get noWatchExpressions => 'No watch expressions';

  @override
  String get addWatch => 'Add Watch';

  @override
  String get add => 'Add';

  @override
  String get addWatchExpression => 'Add Watch Expression';

  @override
  String get eGMyvariableLength => 'e.g., myVariable.length';

  @override
  String get cancel => 'Cancel';

  @override
  String result(Object result) {
    return 'Result: $result';
  }

  @override
  String get evaluateExpression => 'Evaluate expression...';

  @override
  String get projectCreated => 'Project created';

  @override
  String get unknownError => 'Unknown error';

  @override
  String failedToCreateProject(Object error) {
    return 'Failed to create project: $error';
  }

  @override
  String get createNewFlutterProject => 'Create new Flutter project';

  @override
  String get projectNameSnakeCase => 'Project name (snake_case)';

  @override
  String get pleaseEnterAName => 'Please enter a name';

  @override
  String get theNameMustStartWithA =>
      'The name must start with a lowercase letter and contain only lowercase letters, digits and underscores';

  @override
  String get organizationId => 'Organization ID';

  @override
  String get pleaseEnterAnOrganizationId => 'Please enter an Organization ID';

  @override
  String location(Object initialPath) {
    return 'Location: $initialPath';
  }

  @override
  String get creating => 'Creating...';

  @override
  String get create => 'Create';

  @override
  String get noProblemsDetected => 'No problems detected';

  @override
  String lineColumn(Object startLine, Object startColumn) {
    return 'Line $startLine, Column $startColumn';
  }

  @override
  String errorLoadingFile(Object error) {
    return 'Error loading file: $error';
  }

  @override
  String get retry => 'Retry';

  @override
  String get noFileSelected => 'No file selected';

  @override
  String get openProjectFolder => 'Open Project Folder';

  @override
  String saved(Object currentFilePath) {
    return 'Saved: $currentFilePath';
  }

  @override
  String get saveFailed => 'Save failed';

  @override
  String saveError(Object error) {
    return 'Save error: $error';
  }

  @override
  String diagnosticsOnLine(Object line) {
    return 'Diagnostics on Line $line';
  }

  @override
  String lineCol(
      Object severity, Object code, Object startLine, Object startColumn) {
    return '$severity$code (Line $startLine, Col $startColumn)';
  }

  @override
  String editBreakpointAtLine(Object line) {
    return 'Edit Breakpoint at Line $line';
  }

  @override
  String get conditionOptional => 'Condition (optional)';

  @override
  String get eGI5 => 'e.g. i > 5';

  @override
  String get save => 'Save';

  @override
  String references(Object symbolName) {
    return 'References: $symbolName';
  }

  @override
  String found(Object references) {
    return '$references found';
  }

  @override
  String get noReferencesFound => 'No references found';

  @override
  String get noFilesOpen => 'No files open';

  @override
  String get runFlutterApp => 'Run Flutter App';

  @override
  String get buildApk => 'Build APK';

  @override
  String get toggleTerminal => 'Toggle Terminal';

  @override
  String get toggleAiAssistant => 'Toggle AI Assistant';

  @override
  String get saveFile => 'Save File';

  @override
  String get newFlutterProject => 'New Flutter Project';

  @override
  String get addDependencyPubspecAssist => 'Add Dependency (Pubspec Assist)';

  @override
  String get goToDefinition => 'Go to Definition';

  @override
  String get findReferences => 'Find References';

  @override
  String get formatDocument => 'Format Document';

  @override
  String get findInFile => 'Find in File';

  @override
  String get replaceInFile => 'Replace in File';

  @override
  String get searchInWorkspace => 'Search in Workspace';

  @override
  String get renameSymbol => 'Rename Symbol';

  @override
  String get searchSymbols => 'Search Symbols';

  @override
  String get verifyFlutterToolchain => 'Verify Flutter Toolchain';

  @override
  String get run => 'Run';

  @override
  String get terminal => 'Terminal';

  @override
  String get problems => 'Problems';

  @override
  String get debug => 'Debug';

  @override
  String get runner => 'Runner';

  @override
  String get termuxFlutterIde => 'Termux Flutter IDE';

  @override
  String get flutterRun => 'Flutter Run';

  @override
  String get verifyFlutter => 'Verify Flutter';

  @override
  String get openFolder => 'Open Folder';

  @override
  String get cloneFromGithub => 'Clone from GitHub';

  @override
  String get runProject => 'Run Project';

  @override
  String get noProjectOpen => 'No project open';

  @override
  String get setupWizard => 'Setup Wizard';

  @override
  String get terminal2 => 'TERMINAL';

  @override
  String get problems2 => 'PROBLEMS';

  @override
  String get hidePanel => 'Hide Panel';

  @override
  String get closePanel => 'Close Panel';

  @override
  String get runningFlutterDoctor => 'Running flutter doctor...';

  @override
  String get flutterToolchainVerification => 'Flutter Toolchain Verification';

  @override
  String success(Object success) {
    return 'Success: $success';
  }

  @override
  String exitCode(Object exitCode) {
    return 'Exit Code: $exitCode';
  }

  @override
  String get output => 'Output:';

  @override
  String get error2 => 'Error:';

  @override
  String get noProjectOpen2 => 'No Project Open';

  @override
  String get runningFlutterRequiresAnOpenProject =>
      'Running Flutter requires an open project.\n\nPlease open a project folder via the Explorer.';

  @override
  String get preparingProjectEnvironment => 'Preparing project environment...';

  @override
  String get noDefinitionFound => 'No definition found';

  @override
  String get placeCursorOnASymbolTo => 'Place cursor on a symbol to rename.';

  @override
  String get newName => 'New name';

  @override
  String get rename => 'Rename';

  @override
  String get renameFailedOrSymbolNotFound =>
      'Rename failed or symbol not found.';

  @override
  String renamedToEditsInFiles(
      Object result, Object editsApplied, Object filesChanged) {
    return 'Renamed to \"$result\" ($editsApplied edits in $filesChanged files)';
  }

  @override
  String renamedTo(Object result) {
    return 'Renamed to \"$result\"';
  }

  @override
  String thisIsASimulatedAiResponse(Object message) {
    return 'This is a simulated AI response.\nYou said: \"$message\"\n\nI can help you write code, explain code or debug.';
  }

  @override
  String get hiIMYourAiCoding =>
      'Hi! I\'m your AI coding assistant. How can I help you?';

  @override
  String anErrorOccurred(Object error) {
    return 'An error occurred: $error';
  }

  @override
  String get aiAssistant2 => 'AI ASSISTANT';

  @override
  String get clearChat => 'Clear Chat';

  @override
  String get askAiAnything => 'Ask AI anything...';

  @override
  String get runningSystemCheck => 'Running System Check...';

  @override
  String get allTestsFinished => '\n🎉 All tests finished!';

  @override
  String testFailed(Object error) {
    return '❌ Test failed: $error';
  }

  @override
  String get test1TermuxbridgeBasics => '\n[Test 1] TermuxBridge basics';

  @override
  String get checkingTermuxInstallation => '📱 Checking Termux installation...';

  @override
  String get termuxIsInstalled => '✅ Termux is installed';

  @override
  String get termuxIsNotInstalled => '❌ Termux is not installed';

  @override
  String get gettingUid => '🔢 Getting UID...';

  @override
  String get checkingExternalAppsPermission =>
      '🔍 Checking external apps permission...';

  @override
  String status(Object status) {
    return '  Status: $status';
  }

  @override
  String get allowExternalAppsMustBeEnabled =>
      '⚠️ allow-external-apps must be enabled';

  @override
  String get openingTermux => '📱 Opening Termux...';

  @override
  String get enableAllowExternalAppsInThe =>
      '💡 Enable \"Allow external apps\" in the Termux settings';

  @override
  String get waiting10Seconds => '⏳ Waiting 10 seconds...';

  @override
  String get runningWhoami => '👤 Running whoami...';

  @override
  String whoamiFailedExitcode(Object exitCode) {
    return '❌ whoami failed: exitCode=$exitCode';
  }

  @override
  String get test2AutomaticSshSetup => '\n[Test 2] Automatic SSH setup';

  @override
  String get runningSetuptermuxssh => '⚙️ Running setupTermuxSSH...';

  @override
  String get sshSetUp => '✅ SSH set up';

  @override
  String get automaticSetupFailedTryingManualCommands =>
      '⚠️ Automatic setup failed, trying manual commands...';

  @override
  String get installingOpenssh => '📦 Installing openssh...';

  @override
  String get installed => '  ✓ Installed';

  @override
  String get installationFailed => '  ✗ Installation failed';

  @override
  String get startingSshd => '🔐 Starting sshd...';

  @override
  String get started => '  ✓ Started';

  @override
  String get startFailed => '  ✗ Start failed';

  @override
  String get waiting5SecondsForSshdTo =>
      '⏳ Waiting 5 seconds for sshd to get ready...';

  @override
  String get test3SshConnection => '\n[Test 3] SSH connection';

  @override
  String get connecting => '🔐 Connecting...';

  @override
  String get sshConnected => '✅ SSH connected!';

  @override
  String user(Object trim) {
    return '  User: $trim';
  }

  @override
  String get sshConnectionFailed => '❌ SSH connection failed';

  @override
  String sshError(Object error) {
    return '❌ SSH error: $error';
  }

  @override
  String get diagnosing => '🔍 Diagnosing...';

  @override
  String get restartingSshdAndRetrying => '🔄 Restarting sshd and retrying...';

  @override
  String get retrySucceeded => '✅ Retry succeeded';

  @override
  String get retryFailed => '❌ Retry failed';

  @override
  String get test4CommandExecution => '\n[Test 4] Command execution';

  @override
  String get failed => '  ❌ Failed';

  @override
  String get pwdFailed => '  ❌ pwd failed';

  @override
  String get n3FileOperations => '3️⃣ File operations:';

  @override
  String get writeReadDeleteSucceeded => '  ✅ Write/read/delete succeeded';

  @override
  String get fileOperationsFailed => '  ❌ File operations failed';

  @override
  String get termuxCoreServiceTests => 'Termux core service tests';

  @override
  String get testsRunning => 'Tests running...';

  @override
  String get runAllTests => 'Run all tests';

  @override
  String get termuxTests => 'Termux tests';

  @override
  String get termuxDebug => '🔧 Termux Debug';

  @override
  String get clearResults => 'Clear results';

  @override
  String get enterCustomCommand => 'Enter custom command...';

  @override
  String get output2 => '📤 Output:';

  @override
  String get tapInTheTopRightTo =>
      'Tap ▶ in the top right to run all tests\nor enter a custom command';

  @override
  String get running => 'Running...';

  @override
  String get n1TermuxInstallationCheck => '1. Termux installation check';

  @override
  String get installed2 => '✅ Installed';

  @override
  String get notInstalled => '❌ Not installed';

  @override
  String get enabled => '✅ Enabled';

  @override
  String notEnabled(Object status) {
    return '❌ Not enabled ($status)';
  }

  @override
  String get n3OverlayPermission => '3. Overlay permission';

  @override
  String get granted => '✅ Granted';

  @override
  String get notGranted => '⚠️ Not granted';

  @override
  String get n4TermuxEnvironmentVariables => '4. Termux environment variables';

  @override
  String get ok => '✅ OK';

  @override
  String get problem => '❌ Problem';

  @override
  String get n5SshServiceStatus => '5. SSH service status';

  @override
  String get running2 => '✅ Running';

  @override
  String get notStarted => '⚠️ Not started';

  @override
  String get n6BasicCommandEcho => '6. Basic command (echo)';

  @override
  String get success2 => '✅ Success';

  @override
  String failedExit(Object exitCode) {
    return '❌ Failed (exit $exitCode)';
  }

  @override
  String get n7FileSystemLs => '7. File system (ls)';

  @override
  String get failed2 => '❌ Failed';

  @override
  String get n8PathCheck => '8. PATH check';

  @override
  String get correct => '✅ Correct';

  @override
  String get possiblyWrong => '⚠️ Possibly wrong';

  @override
  String get n9FlutterInstallation => '9. Flutter installation';

  @override
  String get notInstalled2 => '⚠️ Not installed';

  @override
  String get exception => '❌ Exception';

  @override
  String get pleaseOpenAProjectFirst => 'Please open a project first';

  @override
  String get restartSession => 'Restart Session';

  @override
  String get noActiveSession => 'No active session';

  @override
  String get newSession => 'New Session';

  @override
  String get retryConnection => 'Retry Connection';

  @override
  String get termuxNotInstalled => 'Termux Not Installed';

  @override
  String get thisIdeRequiresTermuxToProvide =>
      'This IDE requires Termux to provide a Linux environment.';

  @override
  String get installTermuxFDroid => 'Install Termux (F-Droid)';

  @override
  String get iHaveInstalledItRetry => 'I have installed it, Retry';

  @override
  String get explorer2 => 'EXPLORER';

  @override
  String get noFolderOpened => 'No folder opened';

  @override
  String get noFiles => 'No files';

  @override
  String get newFile => 'New File';

  @override
  String get newFolder => 'New Folder';

  @override
  String get refresh => 'Refresh';

  @override
  String get delete => 'Delete';

  @override
  String areYouSureYouWantTo(Object item) {
    return 'Are you sure you want to delete \"$item\"?';
  }

  @override
  String failedToOpenFolderBrowser(Object error) {
    return 'Failed to open folder browser: $error';
  }

  @override
  String get fixPermissions => 'Fix Permissions';

  @override
  String get folderName => 'Folder name';

  @override
  String get selectProjectFolder => 'Select Project Folder';

  @override
  String get goUp => 'Go up';

  @override
  String get noSubdirectories => 'No subdirectories';

  @override
  String get selectThisFolder => 'Select This Folder';

  @override
  String get xiaomiRedmiPoco => 'Xiaomi/Redmi/POCO';

  @override
  String get turnOffBatterySaverChooseNo =>
      'Turn off \"Battery saver\" – choose \"No restrictions\"';

  @override
  String get enableAutostart => 'Enable \"Autostart\"';

  @override
  String get lockTermuxInTheRecentApps =>
      'Lock Termux in the recent apps list (drag down)';

  @override
  String get settingsBatteryPerformanceScenarioSettings =>
      'Settings → Battery & performance → Scenario settings';

  @override
  String get huaweiHonor => 'Huawei/Honor';

  @override
  String get findTermuxSwitchToManageManually =>
      'Find Termux → switch to \"Manage manually\"';

  @override
  String get enableAllThreeOptionsAutoLaunch =>
      'Enable all three options (auto-launch, secondary launch, run in background)';

  @override
  String get settingsBatteryAppLaunchAllowTermux =>
      'Settings → Battery → App launch → allow Termux to run in background';

  @override
  String get settingsBatteryAppLaunch => 'Settings → Battery → App launch';

  @override
  String get turnOffOptimizeBatteryUsageFor =>
      'Turn off \"Optimize battery usage\" for Termux';

  @override
  String get settingsAppsTermuxBattery => 'Settings → Apps → Termux → Battery';

  @override
  String get chooseAllowBackgroundActivity =>
      'Choose \"Allow background activity\"';

  @override
  String get settingsBattery => 'Settings → Battery';

  @override
  String get samsung => 'Samsung';

  @override
  String get backgroundUsageLimitsNeverSleepingApps =>
      'Background usage limits → \"Never sleeping apps\"';

  @override
  String get addTermux => 'Add Termux';

  @override
  String get optionalTurnOffAutoOptimization =>
      '(Optional) Turn off \"Auto optimization\"';

  @override
  String get setTermuxToAllow => 'Set Termux to \"Allow\"';

  @override
  String get settingsBatteryHighPowerConsumption =>
      'Settings → Battery → High power consumption';

  @override
  String get autostartManagerEnableTermux =>
      'Autostart manager → enable Termux';

  @override
  String get chooseUnrestricted => 'Choose \"Unrestricted\"';

  @override
  String get other => 'Other';

  @override
  String get chooseUnrestrictedOrDonTOptimize =>
      'Choose \"Unrestricted\" or \"Don\'t optimize\"';

  @override
  String get theAndroid12PhantomProcessKiller =>
      '\nThe Android 12+ \"Phantom Process Killer\" is terminating Termux processes.\n\nHow to fix:\n\nOption 1: Developer options (recommended)\n1. Settings → About phone → tap \"Build number\" 7 times to enable developer options\n2. Settings → Developer options → disable child process restrictions\n\nOption 2: ADB command (requires a computer)\n\$ adb shell \"settings put global settings_enable_monitor_phantom_procs false\"\n\nOption 3: Keep Termux in the foreground\nRun the termux-wake-lock command\n';

  @override
  String get x11EnvironmentSetup => 'X11 environment setup';

  @override
  String get step1InstallX11InTermux => 'Step 1: Install X11 in Termux';

  @override
  String get runTheFollowingCommandsInThe =>
      'Run the following commands in the Termux terminal:';

  @override
  String get step2InstallTheTermuxX11 => 'Step 2: Install the Termux:X11 app';

  @override
  String get downloadAndInstallTheTermuxX11 =>
      'Download and install the Termux:X11 Android app from GitHub:';

  @override
  String get x11IsInstalledButTheService =>
      'X11 is installed, but the service is not running';

  @override
  String get pleaseDoTheFollowing => 'Please do the following:';

  @override
  String get openTheTermuxX11App => 'Open the Termux:X11 app';

  @override
  String get runInTermux => 'Run in Termux:';

  @override
  String get returnToTheIdeAndRun => 'Return to the IDE and run again';

  @override
  String get tryStartingX11 => 'Try starting X11';

  @override
  String get iHaveInstalledIt => 'I have installed it';

  @override
  String get startingX11Service => 'Starting X11 service...';

  @override
  String get x11ServiceStarted => 'X11 service started!';

  @override
  String get startFailedPleaseOpenTheTermux =>
      'Start failed. Please open the Termux:X11 app manually.';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get sshConnectionFailed2 => 'SSH connection failed';

  @override
  String get anUnknownConnectionErrorOccurredPlease =>
      'An unknown connection error occurred. Please try the following steps:';

  @override
  String get authenticationFailed => 'Authentication failed';

  @override
  String get termuxMayNotBeFullyConfigured =>
      'Termux may not be fully configured (e.g. password authentication is disabled).\nYou can try the \"Auto fix\" or set it up manually:';

  @override
  String get recommendedFixConfigurationAutomatically =>
      'Recommended: fix configuration automatically';

  @override
  String get theIdeWillAutomaticallyTryTo =>
      ' The IDE will automatically try to:\n • enable password authentication in sshd_config\n • reset the password to \"termux\"\n • restart the SSH service';

  @override
  String get fixingSshConfigurationWatchForTermux =>
      'Fixing SSH configuration... watch for Termux permission requests';

  @override
  String get runAutoFix => 'Run auto fix';

  @override
  String get orTroubleshootManually => 'Or troubleshoot manually:';

  @override
  String get checkUsername => 'Check username';

  @override
  String get runWhoamiInTermuxIfIt =>
      'Run whoami in Termux (if it differs from the detected value, enter it below)';

  @override
  String get connectionRefused => 'Connection refused';

  @override
  String get theTermuxSshServiceSshdMay =>
      'The Termux SSH service (sshd) may not be running.\nFollow these steps to start it:';

  @override
  String get openTermux => 'Open Termux';

  @override
  String get tapTheButtonBelowToOpen =>
      'Tap the button below to open the Termux terminal';

  @override
  String get startSshd => 'Start SSHD';

  @override
  String get typeTheSshdCommandAndPress =>
      'Type the sshd command and press Enter';

  @override
  String get checkTheService => 'Check the service';

  @override
  String get ifTheCommandIsNotFound =>
      'If the command is not found, install it with pkg install openssh';

  @override
  String get networkUnreachable => 'Network unreachable';

  @override
  String get cannotConnectToTermuxMakeSure =>
      'Cannot connect to Termux. Make sure Termux is running in the background.\nTry waking Termux up:';

  @override
  String get tapTheButtonBelowAndMake =>
      'Tap the button below and make sure the Termux window is open';

  @override
  String get preventSleep => 'Prevent sleep';

  @override
  String get tapAcquireWakelockInTheTermux =>
      'Tap \"Acquire wakelock\" in the Termux notification';

  @override
  String get ifThisIsYourFirstTime =>
      'If this is your first time, or the steps above did not help, run the full repair command:';

  @override
  String get runTheFullRepairCommand => 'Run the full repair command';

  @override
  String get copyAndPasteTheFollowingCommand =>
      'Copy and paste the following command (set the password to termux):';

  @override
  String get commandCopied => 'Command copied';

  @override
  String get copyCommand => 'Copy command';

  @override
  String get permissionSetup => 'Permission setup';

  @override
  String get retryConnection2 => 'Retry connection';

  @override
  String get enterUsernameManuallyOptional =>
      'Enter username manually (optional)';

  @override
  String get eGU0A1192 => 'e.g. u0_a1192';

  @override
  String usernameSavedRetryingConnection(Object username) {
    return 'Username saved: $username, retrying connection...';
  }

  @override
  String get saveAndRetry => 'Save and retry';

  @override
  String get connectionOk => 'Connection OK';

  @override
  String get termuxNotInstalled2 => 'Termux not installed';

  @override
  String get permissionDenied => 'Permission denied';

  @override
  String get sshServiceNotRunning => 'SSH service not running';

  @override
  String get passwordAuthenticationFailed => 'Password authentication failed';

  @override
  String get connectionTimedOut => 'Connection timed out';

  @override
  String get phantomProcessKillerProcessTerminated =>
      'Phantom Process Killer (process terminated)';

  @override
  String get connectedToTheTermuxSshService =>
      'Connected to the Termux SSH service.';

  @override
  String get theIdeNeedsTheTermuxApp =>
      'The IDE needs the Termux app to work. Please install Termux from F-Droid.';

  @override
  String get termuxDoesNotAllowExternalApps =>
      'Termux does not allow external apps to run commands. This permission must be enabled in Termux.';

  @override
  String get theSshServiceSshdIsNot =>
      'The SSH service (sshd) is not running in Termux. OpenSSH must be installed and the service started.';

  @override
  String get theSshPasswordIsIncorrectThe =>
      'The SSH password is incorrect. The IDE uses \"termux\" as the default password; please reset the password in Termux.';

  @override
  String get termuxMayBeAsleepOrNot =>
      'Termux may be asleep or not running in the background. Please open Termux and acquire a WakeLock.';

  @override
  String get theAndroid12PhantomProcessKiller2 =>
      'The Android 12+ Phantom Process Killer terminated the Termux process (signal 9). This feature must be disabled.';

  @override
  String get anUnexpectedErrorOccurredCheckThe =>
      'An unexpected error occurred. Check the detailed error message or try the full repair command.';

  @override
  String get pleaseInstallTermuxFromFDroid =>
      '# Please install Termux from F-Droid';

  @override
  String get settingsDeveloperOptionsDisableChildProcess =>
      '# Settings → Developer options → disable child process restrictions';

  @override
  String get search3 => 'SEARCH';

  @override
  String get includeExcludeFilter => 'Include/Exclude Filter';

  @override
  String get searchInFiles => 'Search in files...';

  @override
  String get matchCaseCaseSensitive => 'Match Case (Case Sensitive)';

  @override
  String get matchWholeWord => 'Match Whole Word';

  @override
  String get useRegularExpression => 'Use Regular Expression';

  @override
  String get filesToIncludeEGDart => 'files to include (e.g. *.dart)';

  @override
  String get filesToExcludeEGG => 'files to exclude (e.g. *.g.dart)';

  @override
  String get typeToSearchInFiles => 'Type to search in files';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get noCommitHistoryFound => 'No commit history found';

  @override
  String get copyHash => 'Copy Hash';

  @override
  String get viewDiff => 'View Diff';

  @override
  String get checkout => 'Checkout';

  @override
  String copiedHash(Object shortHash) {
    return 'Copied hash: $shortHash';
  }

  @override
  String get noProjectSelected => 'No Project Selected';

  @override
  String get openAProjectToSeeGit => 'Open a project to see Git status';

  @override
  String get localBranches => 'LOCAL BRANCHES';

  @override
  String get remoteBranches => 'REMOTE BRANCHES';

  @override
  String get newBranch => 'New Branch...';

  @override
  String get pull => 'Pull';

  @override
  String get push => 'Push';

  @override
  String get changes => 'CHANGES';

  @override
  String get history => 'HISTORY';

  @override
  String get pulling => 'Pulling...';

  @override
  String pulled(Object stdout) {
    return 'Pulled: $stdout';
  }

  @override
  String pullFailed(Object stderr) {
    return 'Pull Failed: $stderr';
  }

  @override
  String get pushing => 'Pushing...';

  @override
  String get pushSuccessful => 'Push Successful';

  @override
  String pushFailed(Object stderr) {
    return 'Push Failed: $stderr';
  }

  @override
  String switchingTo(Object branch) {
    return 'Switching to $branch...';
  }

  @override
  String nowOn(Object branch) {
    return 'Now on $branch';
  }

  @override
  String checkoutFailed(Object stderr) {
    return 'Checkout Failed: $stderr';
  }

  @override
  String get createNewBranch => 'Create New Branch';

  @override
  String get branchName => 'Branch Name';

  @override
  String get eGFeatureNewFeature => 'e.g. feature/new-feature';

  @override
  String creatingBranch(Object name) {
    return 'Creating branch $name...';
  }

  @override
  String nowOnBranch(Object name) {
    return 'Now on branch $name';
  }

  @override
  String createFailed(Object stderr) {
    return 'Create Failed: $stderr';
  }

  @override
  String get noChangesDetected => 'No changes detected';

  @override
  String get initializeRepo => 'Initialize Repo';

  @override
  String get initGitRepo => 'Init Git Repo?';

  @override
  String get initializeANewGitRepositoryIn =>
      'Initialize a new git repository in this folder?';

  @override
  String get yes => 'Yes';

  @override
  String get discardChanges => 'Discard Changes';

  @override
  String areYouSureYouWantTo2(Object path) {
    return 'Are you sure you want to discard changes in $path?';
  }

  @override
  String get discard => 'Discard';

  @override
  String get messageCtrlEnterToCommit => 'Message (Ctrl+Enter to commit)';

  @override
  String get commit => 'Commit';

  @override
  String get noStagedChanges => 'No Staged Changes';

  @override
  String get commitSuccessful => 'Commit successful';

  @override
  String get commitFailed => 'Commit Failed';

  @override
  String commitError(Object error) {
    return 'Commit Error: $error';
  }

  @override
  String get httpsGithubComUserRepoGit => 'https://github.com/user/repo.git';

  @override
  String get repositoryUrl => 'Repository URL';

  @override
  String willCloneTo(Object currentDirectoryProvider) {
    return 'Will clone to: $currentDirectoryProvider';
  }

  @override
  String get cloningRepository => 'Cloning repository...';

  @override
  String clonedTo(Object clonedPath) {
    return 'Cloned to $clonedPath';
  }

  @override
  String get clone => 'Clone';

  @override
  String get fontSize => 'Font size';

  @override
  String get appTheme => 'App theme';

  @override
  String get editorTheme => 'Editor theme';

  @override
  String get keyboardShortcuts2 => 'Keyboard shortcuts';

  @override
  String get developerTools => 'Developer tools';

  @override
  String get termuxDiagnostics => 'Termux diagnostics';

  @override
  String get testAllTermuxInteractions => 'Test all Termux interactions';

  @override
  String get about => 'About';

  @override
  String get saveFile2 => 'Save file';

  @override
  String get file => 'File';

  @override
  String get quickOpenFile => 'Quick open file';

  @override
  String get closeTab => 'Close tab';

  @override
  String get newTerminal => 'New terminal';

  @override
  String get find => 'Find';

  @override
  String get edit => 'Edit';

  @override
  String get searchProject => 'Search project';

  @override
  String get findAndReplace => 'Find and replace';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get formatDocument2 => 'Format document';

  @override
  String get commandPalette2 => 'Command palette';

  @override
  String get navigation => 'Navigation';

  @override
  String get toggleSidebar => 'Toggle sidebar';

  @override
  String get goToDefinition2 => 'Go to definition';

  @override
  String get findReferences2 => 'Find references';

  @override
  String get runProject2 => 'Run project';

  @override
  String get debugBuild => 'Debug & build';

  @override
  String get toggleBreakpoint => 'Toggle breakpoint';

  @override
  String get cancelClose => 'Cancel / close';

  @override
  String get searchShortcuts => 'Search shortcuts...';

  @override
  String get noMatchingShortcutsFound => 'No matching shortcuts found';

  @override
  String get projectHealth2 => 'PROJECT HEALTH';

  @override
  String get refreshAnalysis => 'Refresh Analysis';

  @override
  String get openAProjectToSeeAnalysis => 'Open a project to see analysis';

  @override
  String get complexFilesRefactorCandidates =>
      'Complex Files (Refactor Candidates)';

  @override
  String get maintainabilityScore => 'Maintainability Score';

  @override
  String lines(Object loc) {
    return '$loc lines';
  }

  @override
  String get establishingSshConnection => 'Establishing SSH connection...\n';

  @override
  String sshConnectionFailedCannotContinueInstalling(
      Object installLog, Object error) {
    return '${installLog}SSH connection failed: $error\nCannot continue installing X11.\n';
  }

  @override
  String get installingTheX11GraphicalEnvironmentThis =>
      'Installing the X11 graphical environment...\nThis installs several packages, please wait.\n\n';

  @override
  String enablingTheX11Repository(Object installLog) {
    return '${installLog}Enabling the X11 repository...\n';
  }

  @override
  String checkingAndRepairingPackageDependenciesApt(Object installLog) {
    return '${installLog}Checking and repairing package dependencies (apt --fix-broken)...\n';
  }

  @override
  String installingTermuxX11NightlyAndPulseaudio(Object installLog) {
    return '${installLog}Installing termux-x11-nightly and pulseaudio...\n';
  }

  @override
  String installationFailed2(Object stderr) {
    return 'Installation failed: $stderr';
  }

  @override
  String settingEnvironmentVariablesBashrc(Object installLog) {
    return '${installLog}Setting environment variables (.bashrc)...\n';
  }

  @override
  String addedDisplayAndTmpdirSettingsTo(Object installLog) {
    return '${installLog}Added DISPLAY and TMPDIR settings to .bashrc\n';
  }

  @override
  String environmentVariablesAlreadyExistSkipping(Object installLog) {
    return '${installLog}Environment variables already exist, skipping.\n';
  }

  @override
  String x11InstallationCompleteRememberToInstall(Object installLog) {
    return '${installLog}X11 installation complete!\nRemember to install the Termux:X11 app on Android.\n';
  }

  @override
  String x11InstallationError(Object installLog, Object error) {
    return '${installLog}X11 installation error: $error\n';
  }

  @override
  String sshConnectionFailedTryingToInstall(Object installLog, Object error) {
    return '${installLog}SSH connection failed: $error\nTrying to install via Bridge...\n';
  }

  @override
  String get initializingInstallerPleaseDoNotClose =>
      'Initializing installer...\nPlease do not close the app.\n\n';

  @override
  String downloadingInstallScript(Object installLog) {
    return '${installLog}Downloading install script...\n';
  }

  @override
  String downloadFailedCode(
      Object exitCode, Object stderr, Object downloadResult) {
    return 'Download failed (Code $exitCode): $stderr\n$downloadResult';
  }

  @override
  String downloadCompleteSettingExecutePermission(Object installLog) {
    return '${installLog}Download complete, setting execute permission...\n';
  }

  @override
  String repairingDependenciesAndInstallingTermuxTools(Object installLog) {
    return '${installLog}Repairing dependencies and installing termux-tools...\n';
  }

  @override
  String runningInstallScriptThisMayTake(Object installLog) {
    return '${installLog}Running install script...\nThis may take 5-10 minutes.\n';
  }

  @override
  String initializingInstallerPleaseDoNotClose2(Object logResult) {
    return 'Initializing installer...\nPlease do not close the app.\n\nDownloading install script...\nDownload complete, setting execute permission...\nRunning install script...\nThis may take 5-10 minutes.\n$logResult';
  }

  @override
  String fixingExecutablePathsShebangsOfFlutter(Object installLog) {
    return '${installLog}Fixing executable paths (shebangs) of Flutter and its SDK...\n';
  }

  @override
  String installScriptFinishedFlutterIsReady(Object installLog) {
    return '${installLog}Install script finished, Flutter is ready.\n';
  }

  @override
  String installScriptFinishedButTheFlutter(Object installLog) {
    return '${installLog}Install script finished, but the flutter command was not found.\nSee the log above for details.\n';
  }

  @override
  String errorDuringInstallation(Object installLog, Object error) {
    return '${installLog}Error during installation: $error\n';
  }

  @override
  String startingInstallScriptFallbackSwitchTo(Object installLog) {
    return '${installLog}Starting install script (fallback)...\nSwitch to Termux to see the progress\n';
  }

  @override
  String installCommandSentToTermuxCheck(Object installLog) {
    return '${installLog}Install command sent to Termux\nCheck the Termux app to follow the progress\n';
  }

  @override
  String sendingFailed(Object installLog, Object error) {
    return '${installLog}Sending failed: $error\n';
  }

  @override
  String sshConnectionFailedPleaseCheckThe(Object installLog, Object error) {
    return '${installLog}SSH connection failed: $error\nPlease check the connection settings first.\n';
  }

  @override
  String get updatingSystemPackagesAndInstallingGit =>
      'Updating system packages and installing Git...\nThis may take a few minutes, please do not close the app.\n\n';

  @override
  String runningPkgUpgradeYPkgInstall(Object installLog) {
    return '${installLog}Running: pkg upgrade -y && pkg install git curl wget\n(config file overwrites are declined automatically to keep the defaults)\n\n';
  }

  @override
  String installationSuccessfulGitIsReadyThe(Object installLog) {
    return '${installLog}Installation successful!\nGit is ready.\nThe system has been updated.\n';
  }

  @override
  String installationFailedCode(
      Object installLog, Object exitCode, Object stderr, Object stdout) {
    return '${installLog}Installation failed (Code $exitCode):\n$stderr\n$stdout\n';
  }

  @override
  String anErrorOccurred2(Object installLog, Object error) {
    return '${installLog}An error occurred: $error\n';
  }

  @override
  String get configuringTermuxPermissionsPleaseDoNot =>
      'Configuring Termux permissions...\nPlease do not close the app.\n\n';

  @override
  String tryingToConnect(Object installLog) {
    return '${installLog}Trying to connect...\n';
  }

  @override
  String sshConnectionFailedCannotConfigureAutomatically(Object installLog) {
    return '${installLog}SSH connection failed, cannot configure automatically.\nPlease run the command manually.\n';
  }

  @override
  String sshConnectedWritingConfigFile(Object installLog) {
    return '${installLog}SSH connected, writing config file...\n';
  }

  @override
  String configurationSuccessfulAllowExternalAppsIs(Object installLog) {
    return '${installLog}Configuration successful!\nallow-external-apps is enabled.\nSettings reloaded.\n';
  }

  @override
  String configurationFailedCode(
      Object installLog, Object exitCode, Object stderr, Object stdout) {
    return '${installLog}Configuration failed (Code $exitCode):\n$stderr\n$stdout\n';
  }

  @override
  String get verifyingTermuxConnectionPermission =>
      'Verifying Termux connection permission...\n';

  @override
  String connectionVerifiedPermissionsAreSetCorrectly(Object installLog) {
    return '$installLog✅ Connection verified!\nPermissions are set correctly.\n';
  }

  @override
  String verificationFailedMakeSureYouRan(Object installLog) {
    return '$installLog❌ Verification failed.\nMake sure you ran the command manually and granted permission.\n';
  }

  @override
  String anErrorOccurredPermissionMayHave(Object installLog) {
    return '$installLog❌ An error occurred (permission may have been denied):\nMake sure the app has the \"Run commands\" permission in Android settings.\n';
  }

  @override
  String get connect => 'Connect';

  @override
  String get authenticate => 'Authenticate';

  @override
  String get getTerminal => 'Get terminal';

  @override
  String get connected => '✓ Connected';

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get openingSocketConnection => 'Opening socket connection...';

  @override
  String get verifyingSshCredentials => 'Verifying SSH credentials...';

  @override
  String get openingTerminalShell => 'Opening terminal shell...';

  @override
  String get incompatibleTermuxVersion => 'Incompatible Termux version';

  @override
  String get googlePlayVersionDetectedThisVersion =>
      'Google Play version detected. This version is no longer maintained and does not support external commands.\nPlease uninstall it and use the GitHub or F-Droid version instead.';

  @override
  String get downloadLatestGithub => 'Download latest (GitHub)';

  @override
  String get termuxInstalled => 'Termux installed';

  @override
  String get termuxAppDetected => 'Termux app detected';

  @override
  String get pleaseInstallTheTermuxAppFirst =>
      'Please install the Termux app first (GitHub or F-Droid version recommended)';

  @override
  String get runCommandPermission => 'RUN_COMMAND permission';

  @override
  String get runCommandPermissionGranted => 'Run command permission granted';

  @override
  String get youMustGrantTheRunCommands =>
      'You must grant the \"Run commands\" permission manually (App info → Permissions → More)';

  @override
  String get checkAgain => 'Check again';

  @override
  String get externalAppsMayRunCommands => 'External apps may run commands';

  @override
  String get permissionDetectedButTermuxRefusesTo =>
      'Permission detected, but Termux refuses to run commands. Run the command, then tap \"Check again\"';

  @override
  String get grantTheRunCommandPermissionAbove =>
      'Grant the RUN_COMMAND permission above first';

  @override
  String get copyAndOpenTermux => 'Copy and open Termux';

  @override
  String get copiedOpeningTermux => 'Copied! Opening Termux...';

  @override
  String get drawOverAppsPermission => 'Draw over apps permission';

  @override
  String get overlayPermissionGranted => 'Overlay permission granted';

  @override
  String get android10NeedsThisPermissionTo =>
      'Android 10+ needs this permission to start the foreground terminal automatically';

  @override
  String get openSettings => 'Open settings';

  @override
  String get termuxEnvironmentVariables => 'Termux environment variables';

  @override
  String get prefixIsSetCorrectly => 'PREFIX is set correctly';

  @override
  String get cannotAccessPrefixUsrBin => 'Cannot access \$PREFIX/usr/bin';

  @override
  String get fix => 'Fix';

  @override
  String get sshServiceStatus => 'SSH service status';

  @override
  String get sshdIsRunningPort8022 => 'sshd is running (port 8022)';

  @override
  String get sshdServiceNotDetected => 'sshd service not detected';

  @override
  String get start => 'Start';

  @override
  String batteryOptimization(Object oem) {
    return 'Battery optimization ($oem)';
  }

  @override
  String get batteryOptimizationExemption => 'Battery optimization exemption';

  @override
  String deviceDetectedTurnOffTheBattery(Object oem) {
    return '$oem device detected. Turn off the battery restrictions manually to keep Termux from disconnecting';
  }

  @override
  String get exemptingTermuxFromBatteryOptimizationIs =>
      'Exempting Termux from battery optimization is recommended so the system does not kill the service';

  @override
  String setupGuide(Object vendor) {
    return '$vendor setup guide';
  }

  @override
  String get followTheseStepsToKeepThe =>
      'Follow these steps to keep the system from killing background apps:';

  @override
  String settingsPath(Object settingsPath) {
    return 'Settings path: $settingsPath';
  }

  @override
  String get guideCopied => 'Guide copied';

  @override
  String get copyGuide => 'Copy guide';

  @override
  String get openBatterySettings => 'Open battery settings';

  @override
  String get cannotOpenTheBrowserTheGithub =>
      'Cannot open the browser, the GitHub download link was copied';

  @override
  String get termuxEnvironmentProblem => 'Termux environment problem';

  @override
  String get cannotAccessPrefixUsrBin2 => 'Cannot access \$PREFIX/usr/bin.\n\n';

  @override
  String get thisMayBeBecauseTermuxIs =>
      'This may be because Termux is not installed correctly, or storage permission is not granted.\n\n';

  @override
  String get tryReinstallingTermuxOrRunningTermux =>
      'Try reinstalling Termux or running termux-setup-storage.';

  @override
  String get fixCommandCopied => 'Fix command copied';

  @override
  String get copyFixCommandTermuxSetupStorage =>
      'Copy fix command (termux-setup-storage)';

  @override
  String get tryingToStartTheSshService => 'Trying to start the SSH service...';

  @override
  String get environmentCheck => 'Environment check';

  @override
  String get checkingTheTermuxEnvironment =>
      'Checking the Termux environment...';

  @override
  String get continueSetup => 'Continue setup';

  @override
  String get copied => 'Copied';

  @override
  String get afterwardsComeBackHereAndTap =>
      'Afterwards, come back here and tap \"Retry connection\"';

  @override
  String get gotIt => 'Got it';

  @override
  String get detectedSshUsername => 'Detected SSH username';

  @override
  String get cannotDetectUsernameAutomatically =>
      'Cannot detect username automatically';

  @override
  String uid(Object uid) {
    return 'UID: $uid';
  }

  @override
  String get pleaseEnterItManually => 'Please enter it manually';

  @override
  String get change => 'Change';

  @override
  String get ifTheConnectionFailsRunWhoami =>
      '💡 If the connection fails, run whoami in Termux to check the username';

  @override
  String get setSshUsername => 'Set SSH username';

  @override
  String get enterTheUsernameThatWhoamiShows =>
      'Enter the username that whoami shows in Termux:';

  @override
  String usernameSaved(Object username) {
    return 'Username saved: $username';
  }

  @override
  String get settingUpPermissions => 'Setting up permissions...';

  @override
  String get allowExternalApps => 'Allow external apps';

  @override
  String get soTheIdeCanRunCommands =>
      'So the IDE can run commands in Termux,\nexternal app access must be enabled in Termux.';

  @override
  String get runTheFollowingCommandInTermux =>
      'Run the following command in Termux:';

  @override
  String get tipThisPermissionCanOnlyBe =>
      '💡 Tip: this permission can only be set manually, not automatically.\nContinue with the next step afterwards.';

  @override
  String get testConnectionTapWhenDone => 'Test connection (tap when done)';

  @override
  String get commandCopiedToClipboard => 'Command copied to clipboard';

  @override
  String get copyCommandAndOpenTermux => 'Copy command and open Termux';

  @override
  String get iMDoneContinue => 'I\'m done, continue';

  @override
  String get repairingEnvironmentAndInstallingDependencies =>
      'Repairing environment and installing dependencies...';

  @override
  String get dependencyCheck => 'Dependency check';

  @override
  String get toMakeSureTheIdeWorks =>
      'To make sure the IDE works, the following components need to be checked and installed:\n\n• Git (version control)\n• Compilers (Clang, CMake, Ninja)\n• GUI libraries (GTK3)\n• System package update (pkg upgrade)';

  @override
  String get gitIsInstalledAndTheEnvironment =>
      'Git is installed and the environment is OK';

  @override
  String get nextStep => 'Next step';

  @override
  String get gitIsMissingOrDependenciesAre =>
      'Git is missing or dependencies are not met';

  @override
  String get fixEnvironmentWithOneTapRecommended =>
      'Fix environment with one tap (recommended)';

  @override
  String get skipNotRecommended => 'Skip (not recommended)';

  @override
  String get termuxNotDetected => 'Termux not detected';

  @override
  String get thisAppNeedsTheTermuxEnvironment =>
      'This app needs the Termux environment.\nPlease install Termux first (F-Droid version recommended).';

  @override
  String get downloadFromFDroid => 'Download from F-Droid';

  @override
  String get iHaveInstalledItContinue => 'I have installed it, continue';

  @override
  String get graphicalInterfaceX11Setup => 'Graphical interface (X11) setup';

  @override
  String get toDisplayTheScreensOfFlutter =>
      'To display the screens of Flutter apps,\nthe X11 display server must be installed.';

  @override
  String get n1RequiredPackages => '1. Required packages';

  @override
  String get installX11WithOneTapAuto => 'Install X11 with one tap (auto fix)';

  @override
  String get n2InstallTheTermuxX11App => '2. Install the Termux:X11 app';

  @override
  String get downloadAndInstallTheCompanionAndroid =>
      'Download and install the companion Android app:';

  @override
  String get downloadFromGithub => 'Download from GitHub';

  @override
  String get skipCommandLineOnly => 'Skip (command line only)';

  @override
  String get iMDoneNext => 'I\'m done, next';

  @override
  String get welcomeToTermuxFlutterIde => 'Welcome to Termux Flutter IDE';

  @override
  String get thisWizardHelpsYouSetUp =>
      'This wizard helps you set up a Flutter development environment in Termux.\nWe will check the SSH connection and install the required tools.';

  @override
  String get sshConnected2 => 'SSH connected';

  @override
  String get notConnectedToTermuxYet => 'Not connected to Termux yet';

  @override
  String get n1RunTheCommandInTermux =>
      '1. Run the command in Termux (Port: 8022)';

  @override
  String get noteIfYouSetItUp =>
      'Note: if you set it up manually, set the password to termux';

  @override
  String get startAutomaticSetup => 'Start automatic setup';

  @override
  String get theIdeWillTryToSet =>
      'The IDE will try to set up the Termux SSH environment in the background.';

  @override
  String get watchTheNotificationBarAndAllow =>
      'Watch the notification bar and allow any Termux permission requests.';

  @override
  String get startSetup => 'Start setup';

  @override
  String get connected2 => 'Connected!';

  @override
  String get theSshEnvironmentIsSetUp =>
      'The SSH environment is set up, you can continue.';

  @override
  String get great => 'Great';

  @override
  String get settingUp => 'Setting up...';

  @override
  String get n2TryAutomaticSshSetup => '2. Try automatic SSH setup';

  @override
  String get havingTroublePermissionsAndPassword =>
      'Having trouble? (permissions and password)';

  @override
  String get ifAutomaticSshSetupDoesNothing =>
      'If \"Automatic SSH setup\" does nothing:';

  @override
  String get makeSureYouRanTheCommand =>
      'Make sure you ran the command in the \"Permission setup\" step and enabled \"Allow external apps\", otherwise the IDE cannot control Termux.';

  @override
  String get ifYouSeeADisplayOver =>
      'If you see a \"Display over other apps\" error:';

  @override
  String get grantOverlayPermission => 'Grant overlay permission';

  @override
  String get manualSetupReminder => 'Manual setup reminder:';

  @override
  String get ifAutomaticSetupFailsRunPasswd =>
      'If automatic setup fails, run passwd in Termux and set the password to termux, then run sshd to start the service.';

  @override
  String get flutterInstalled => 'Flutter installed';

  @override
  String get yourDevelopmentEnvironmentIsReady =>
      'Your development environment is ready!';

  @override
  String get installingFlutter => 'Installing Flutter...';

  @override
  String get installationMayTake1020Minutes =>
      'Installation may take 10-20 minutes\nKeep a stable network connection and Termux in the foreground';

  @override
  String get iFinishedInstallingInTermuxCheck =>
      'I finished installing in Termux, check now';

  @override
  String get installFlutterSdk => 'Install Flutter SDK';

  @override
  String get tapTheButtonBelowToInstall =>
      'Tap the button below to install the Flutter development environment automatically\n(using the termux-flutter-wsl script)';

  @override
  String get installationStartedCheckTheTermuxApp =>
      'Installation started, check the Termux app';

  @override
  String get installFlutterWithOneTap => 'Install Flutter with one tap';

  @override
  String get alreadyInstalledSkip => 'Already installed (skip)';

  @override
  String get advancedManualInstallation => 'Advanced: manual installation';

  @override
  String get runTheFollowingCommandsInTermux =>
      'Run the following commands in Termux:';

  @override
  String get setupComplete => 'Setup complete!';

  @override
  String get youCanNowStartDevelopingApps =>
      'You can now start developing apps with Termux Flutter IDE.';

  @override
  String get iVeEnabledItNext => 'I\'ve enabled it, next';

  @override
  String get next2 => 'Next';

  @override
  String get skipUseBridge => 'Skip (use Bridge)';

  @override
  String get startCoding => 'Start coding';

  @override
  String get noConfigurations => 'No Configurations';

  @override
  String failedToOpenConfig(Object error) {
    return 'Failed to open config: $error';
  }

  @override
  String get editConfigurations => 'Edit Configurations';

  @override
  String get adbWirelessConnect => 'ADB Wireless Connect';

  @override
  String get enterIpPortEG192 => 'Enter IP:Port (e.g. 192.168.1.5:5555)';

  @override
  String get ipPort => 'IP:Port';

  @override
  String get adbConnect => 'ADB Connect';

  @override
  String get hotReloadR => 'Hot Reload (r)';

  @override
  String get hotRestartR => 'Hot Restart (R)';

  @override
  String get debugConsole => 'Debug Console';

  @override
  String get filter => 'Filter';

  @override
  String get clearConsole => 'Clear Console';

  @override
  String get pleaseOpenAFlutterProjectFirst =>
      'Please open a Flutter project first';

  @override
  String get bridgeConnectionFailed => 'Bridge connection failed';

  @override
  String bridgeConnectionFailed2(Object error) {
    return 'Bridge connection failed: $error';
  }

  @override
  String get thisFolderIsNotAValid =>
      'This folder is not a valid Flutter project';

  @override
  String get pleaseInstallTheTermuxX11App =>
      'Please install the Termux:X11 app first (see the setup wizard)';

  @override
  String runError(Object error) {
    return 'Run error: $error';
  }

  @override
  String get flutterBuildApkFailed => 'flutter build apk failed';

  @override
  String get termuxX11Required => 'Termux:X11 required';

  @override
  String get termuxCannotShowGraphicalInterfacesBy =>
      'Termux cannot show graphical interfaces by itself; Termux:X11 is needed to display windows on Android.';

  @override
  String get termuxX11IsNotInstalledOn =>
      'Termux:X11 is not installed on your device.';

  @override
  String get download => 'Download';

  @override
  String get installedRetry => 'Installed (retry)';

  @override
  String get hotReload => 'Hot Reload';

  @override
  String get restart => 'Restart';

  @override
  String get stopQ => 'Stop (q)';

  @override
  String get connecting2 => 'Connecting...';

  @override
  String get running3 => 'Running';

  @override
  String get stopped => 'Stopped';

  @override
  String get error3 => 'Error';

  @override
  String get unknown => 'Unknown';

  @override
  String get oemPathXiaomiApps =>
      'Settings → App settings → Manage apps → Termux';

  @override
  String get oemPathHuaweiAppLaunch => 'Settings → Apps → App launch';

  @override
  String get oemPathOppoBattery => 'Settings → Battery → More battery settings';

  @override
  String get oemPathSamsungBattery =>
      'Settings → Battery and device care → Battery';

  @override
  String get oemPathVivoHighPower =>
      'Settings → More settings → Apps → High power consumption';

  @override
  String get oemPathAsusPowerMaster => 'Settings → Battery → PowerMaster';

  @override
  String get oemPathAppsTermuxBattery => 'Settings → Apps → Termux → Battery';
}
