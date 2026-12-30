import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Termux Flutter IDE'**
  String get appTitle;

  /// No description provided for @quickFix.
  ///
  /// In en, this message translates to:
  /// **'Quick Fix'**
  String get quickFix;

  /// No description provided for @noQuickFixesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No quick fixes available'**
  String get noQuickFixesAvailable;

  /// No description provided for @searchSymbolsClassFunction.
  ///
  /// In en, this message translates to:
  /// **'Search symbols: class, function...'**
  String get searchSymbolsClassFunction;

  /// No description provided for @keyboardShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keyboard Shortcuts'**
  String get keyboardShortcuts;

  /// No description provided for @recentFiles.
  ///
  /// In en, this message translates to:
  /// **'Recent Files'**
  String get recentFiles;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String error(Object error);

  /// No description provided for @noRecentFiles.
  ///
  /// In en, this message translates to:
  /// **'No recent files'**
  String get noRecentFiles;

  /// No description provided for @addDependency.
  ///
  /// In en, this message translates to:
  /// **'Add Dependency'**
  String get addDependency;

  /// No description provided for @searchPackagesOnPubDev.
  ///
  /// In en, this message translates to:
  /// **'Search packages on pub.dev...'**
  String get searchPackagesOnPubDev;

  /// No description provided for @toggleReplace.
  ///
  /// In en, this message translates to:
  /// **'Toggle Replace'**
  String get toggleReplace;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @matchCase.
  ///
  /// In en, this message translates to:
  /// **'Match case'**
  String get matchCase;

  /// No description provided for @wholeWord.
  ///
  /// In en, this message translates to:
  /// **'Whole word'**
  String get wholeWord;

  /// No description provided for @regularExpression.
  ///
  /// In en, this message translates to:
  /// **'Regular expression'**
  String get regularExpression;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace...'**
  String get replace;

  /// No description provided for @replace2.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace2;

  /// No description provided for @replaceAll.
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get replaceAll;

  /// No description provided for @typeACommand.
  ///
  /// In en, this message translates to:
  /// **'Type a command...'**
  String get typeACommand;

  /// No description provided for @flutterIsNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Flutter is not installed'**
  String get flutterIsNotInstalled;

  /// No description provided for @toCreateAFlutterProjectInstall.
  ///
  /// In en, this message translates to:
  /// **'To create a Flutter project, install the Flutter SDK in Termux first.'**
  String get toCreateAFlutterProjectInstall;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @runTheInstallCommandInTermux.
  ///
  /// In en, this message translates to:
  /// **'Run the install command in Termux'**
  String get runTheInstallCommandInTermux;

  /// No description provided for @manualInstall.
  ///
  /// In en, this message translates to:
  /// **'Manual install'**
  String get manualInstall;

  /// No description provided for @installNow.
  ///
  /// In en, this message translates to:
  /// **'Install now'**
  String get installNow;

  /// No description provided for @codeActions.
  ///
  /// In en, this message translates to:
  /// **'Code Actions'**
  String get codeActions;

  /// No description provided for @noActionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No actions available'**
  String get noActionsAvailable;

  /// No description provided for @moveCursorToALineWith.
  ///
  /// In en, this message translates to:
  /// **'Move cursor to a line with issues to see suggestions'**
  String get moveCursorToALineWith;

  /// No description provided for @failedToLoadActions.
  ///
  /// In en, this message translates to:
  /// **'Failed to load actions'**
  String get failedToLoadActions;

  /// No description provided for @applying.
  ///
  /// In en, this message translates to:
  /// **'Applying: {title}'**
  String applying(Object title);

  /// No description provided for @actionAppliedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'✓ Action applied successfully'**
  String get actionAppliedSuccessfully;

  /// No description provided for @failedToApplyAction.
  ///
  /// In en, this message translates to:
  /// **'Failed to apply action: {error}'**
  String failedToApplyAction(Object error);

  /// No description provided for @quickInfo.
  ///
  /// In en, this message translates to:
  /// **'Quick Info'**
  String get quickInfo;

  /// No description provided for @noHoverInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No hover information available'**
  String get noHoverInformationAvailable;

  /// No description provided for @projectHealth.
  ///
  /// In en, this message translates to:
  /// **'Project Health'**
  String get projectHealth;

  /// No description provided for @explorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get explorer;

  /// No description provided for @search2.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search2;

  /// No description provided for @sourceControl.
  ///
  /// In en, this message translates to:
  /// **'Source Control'**
  String get sourceControl;

  /// No description provided for @runAndDebug.
  ///
  /// In en, this message translates to:
  /// **'Run and Debug'**
  String get runAndDebug;

  /// No description provided for @commandPalette.
  ///
  /// In en, this message translates to:
  /// **'Command Palette'**
  String get commandPalette;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistant;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cut;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @variables.
  ///
  /// In en, this message translates to:
  /// **'VARIABLES'**
  String get variables;

  /// No description provided for @watch.
  ///
  /// In en, this message translates to:
  /// **'WATCH'**
  String get watch;

  /// No description provided for @callStack.
  ///
  /// In en, this message translates to:
  /// **'CALL STACK'**
  String get callStack;

  /// No description provided for @breakpoints.
  ///
  /// In en, this message translates to:
  /// **'BREAKPOINTS'**
  String get breakpoints;

  /// No description provided for @stepOver.
  ///
  /// In en, this message translates to:
  /// **'Step Over'**
  String get stepOver;

  /// No description provided for @stepInto.
  ///
  /// In en, this message translates to:
  /// **'Step Into'**
  String get stepInto;

  /// No description provided for @stepOut.
  ///
  /// In en, this message translates to:
  /// **'Step Out'**
  String get stepOut;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @noVariables.
  ///
  /// In en, this message translates to:
  /// **'No variables'**
  String get noVariables;

  /// No description provided for @noCallStack.
  ///
  /// In en, this message translates to:
  /// **'No call stack'**
  String get noCallStack;

  /// No description provided for @noBreakpoints.
  ///
  /// In en, this message translates to:
  /// **'No breakpoints'**
  String get noBreakpoints;

  /// No description provided for @line.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String line(Object line);

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition: {condition}'**
  String condition(Object condition);

  /// No description provided for @noWatchExpressions.
  ///
  /// In en, this message translates to:
  /// **'No watch expressions'**
  String get noWatchExpressions;

  /// No description provided for @addWatch.
  ///
  /// In en, this message translates to:
  /// **'Add Watch'**
  String get addWatch;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addWatchExpression.
  ///
  /// In en, this message translates to:
  /// **'Add Watch Expression'**
  String get addWatchExpression;

  /// No description provided for @eGMyvariableLength.
  ///
  /// In en, this message translates to:
  /// **'e.g., myVariable.length'**
  String get eGMyvariableLength;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result: {result}'**
  String result(Object result);

  /// No description provided for @evaluateExpression.
  ///
  /// In en, this message translates to:
  /// **'Evaluate expression...'**
  String get evaluateExpression;

  /// No description provided for @projectCreated.
  ///
  /// In en, this message translates to:
  /// **'Project created'**
  String get projectCreated;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknownError;

  /// No description provided for @failedToCreateProject.
  ///
  /// In en, this message translates to:
  /// **'Failed to create project: {error}'**
  String failedToCreateProject(Object error);

  /// No description provided for @createNewFlutterProject.
  ///
  /// In en, this message translates to:
  /// **'Create new Flutter project'**
  String get createNewFlutterProject;

  /// No description provided for @projectNameSnakeCase.
  ///
  /// In en, this message translates to:
  /// **'Project name (snake_case)'**
  String get projectNameSnakeCase;

  /// No description provided for @pleaseEnterAName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get pleaseEnterAName;

  /// No description provided for @theNameMustStartWithA.
  ///
  /// In en, this message translates to:
  /// **'The name must start with a lowercase letter and contain only lowercase letters, digits and underscores'**
  String get theNameMustStartWithA;

  /// No description provided for @organizationId.
  ///
  /// In en, this message translates to:
  /// **'Organization ID'**
  String get organizationId;

  /// No description provided for @pleaseEnterAnOrganizationId.
  ///
  /// In en, this message translates to:
  /// **'Please enter an Organization ID'**
  String get pleaseEnterAnOrganizationId;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location: {initialPath}'**
  String location(Object initialPath);

  /// No description provided for @creating.
  ///
  /// In en, this message translates to:
  /// **'Creating...'**
  String get creating;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @noProblemsDetected.
  ///
  /// In en, this message translates to:
  /// **'No problems detected'**
  String get noProblemsDetected;

  /// No description provided for @lineColumn.
  ///
  /// In en, this message translates to:
  /// **'Line {startLine}, Column {startColumn}'**
  String lineColumn(Object startLine, Object startColumn);

  /// No description provided for @errorLoadingFile.
  ///
  /// In en, this message translates to:
  /// **'Error loading file: {error}'**
  String errorLoadingFile(Object error);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noFileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get noFileSelected;

  /// No description provided for @openProjectFolder.
  ///
  /// In en, this message translates to:
  /// **'Open Project Folder'**
  String get openProjectFolder;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {currentFilePath}'**
  String saved(Object currentFilePath);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed'**
  String get saveFailed;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Save error: {error}'**
  String saveError(Object error);

  /// No description provided for @diagnosticsOnLine.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics on Line {line}'**
  String diagnosticsOnLine(Object line);

  /// No description provided for @lineCol.
  ///
  /// In en, this message translates to:
  /// **'{severity}{code} (Line {startLine}, Col {startColumn})'**
  String lineCol(
      Object severity, Object code, Object startLine, Object startColumn);

  /// No description provided for @editBreakpointAtLine.
  ///
  /// In en, this message translates to:
  /// **'Edit Breakpoint at Line {line}'**
  String editBreakpointAtLine(Object line);

  /// No description provided for @conditionOptional.
  ///
  /// In en, this message translates to:
  /// **'Condition (optional)'**
  String get conditionOptional;

  /// No description provided for @eGI5.
  ///
  /// In en, this message translates to:
  /// **'e.g. i > 5'**
  String get eGI5;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @references.
  ///
  /// In en, this message translates to:
  /// **'References: {symbolName}'**
  String references(Object symbolName);

  /// No description provided for @found.
  ///
  /// In en, this message translates to:
  /// **'{references} found'**
  String found(Object references);

  /// No description provided for @noReferencesFound.
  ///
  /// In en, this message translates to:
  /// **'No references found'**
  String get noReferencesFound;

  /// No description provided for @noFilesOpen.
  ///
  /// In en, this message translates to:
  /// **'No files open'**
  String get noFilesOpen;

  /// No description provided for @runFlutterApp.
  ///
  /// In en, this message translates to:
  /// **'Run Flutter App'**
  String get runFlutterApp;

  /// No description provided for @buildApk.
  ///
  /// In en, this message translates to:
  /// **'Build APK'**
  String get buildApk;

  /// No description provided for @toggleTerminal.
  ///
  /// In en, this message translates to:
  /// **'Toggle Terminal'**
  String get toggleTerminal;

  /// No description provided for @toggleAiAssistant.
  ///
  /// In en, this message translates to:
  /// **'Toggle AI Assistant'**
  String get toggleAiAssistant;

  /// No description provided for @saveFile.
  ///
  /// In en, this message translates to:
  /// **'Save File'**
  String get saveFile;

  /// No description provided for @newFlutterProject.
  ///
  /// In en, this message translates to:
  /// **'New Flutter Project'**
  String get newFlutterProject;

  /// No description provided for @addDependencyPubspecAssist.
  ///
  /// In en, this message translates to:
  /// **'Add Dependency (Pubspec Assist)'**
  String get addDependencyPubspecAssist;

  /// No description provided for @goToDefinition.
  ///
  /// In en, this message translates to:
  /// **'Go to Definition'**
  String get goToDefinition;

  /// No description provided for @findReferences.
  ///
  /// In en, this message translates to:
  /// **'Find References'**
  String get findReferences;

  /// No description provided for @formatDocument.
  ///
  /// In en, this message translates to:
  /// **'Format Document'**
  String get formatDocument;

  /// No description provided for @findInFile.
  ///
  /// In en, this message translates to:
  /// **'Find in File'**
  String get findInFile;

  /// No description provided for @replaceInFile.
  ///
  /// In en, this message translates to:
  /// **'Replace in File'**
  String get replaceInFile;

  /// No description provided for @searchInWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Search in Workspace'**
  String get searchInWorkspace;

  /// No description provided for @renameSymbol.
  ///
  /// In en, this message translates to:
  /// **'Rename Symbol'**
  String get renameSymbol;

  /// No description provided for @searchSymbols.
  ///
  /// In en, this message translates to:
  /// **'Search Symbols'**
  String get searchSymbols;

  /// No description provided for @verifyFlutterToolchain.
  ///
  /// In en, this message translates to:
  /// **'Verify Flutter Toolchain'**
  String get verifyFlutterToolchain;

  /// No description provided for @run.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get run;

  /// No description provided for @terminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get terminal;

  /// No description provided for @problems.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get problems;

  /// No description provided for @debug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get debug;

  /// No description provided for @runner.
  ///
  /// In en, this message translates to:
  /// **'Runner'**
  String get runner;

  /// No description provided for @termuxFlutterIde.
  ///
  /// In en, this message translates to:
  /// **'Termux Flutter IDE'**
  String get termuxFlutterIde;

  /// No description provided for @flutterRun.
  ///
  /// In en, this message translates to:
  /// **'Flutter Run'**
  String get flutterRun;

  /// No description provided for @verifyFlutter.
  ///
  /// In en, this message translates to:
  /// **'Verify Flutter'**
  String get verifyFlutter;

  /// No description provided for @openFolder.
  ///
  /// In en, this message translates to:
  /// **'Open Folder'**
  String get openFolder;

  /// No description provided for @cloneFromGithub.
  ///
  /// In en, this message translates to:
  /// **'Clone from GitHub'**
  String get cloneFromGithub;

  /// No description provided for @runProject.
  ///
  /// In en, this message translates to:
  /// **'Run Project'**
  String get runProject;

  /// No description provided for @noProjectOpen.
  ///
  /// In en, this message translates to:
  /// **'No project open'**
  String get noProjectOpen;

  /// No description provided for @setupWizard.
  ///
  /// In en, this message translates to:
  /// **'Setup Wizard'**
  String get setupWizard;

  /// No description provided for @terminal2.
  ///
  /// In en, this message translates to:
  /// **'TERMINAL'**
  String get terminal2;

  /// No description provided for @problems2.
  ///
  /// In en, this message translates to:
  /// **'PROBLEMS'**
  String get problems2;

  /// No description provided for @hidePanel.
  ///
  /// In en, this message translates to:
  /// **'Hide Panel'**
  String get hidePanel;

  /// No description provided for @closePanel.
  ///
  /// In en, this message translates to:
  /// **'Close Panel'**
  String get closePanel;

  /// No description provided for @runningFlutterDoctor.
  ///
  /// In en, this message translates to:
  /// **'Running flutter doctor...'**
  String get runningFlutterDoctor;

  /// No description provided for @flutterToolchainVerification.
  ///
  /// In en, this message translates to:
  /// **'Flutter Toolchain Verification'**
  String get flutterToolchainVerification;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success: {success}'**
  String success(Object success);

  /// No description provided for @exitCode.
  ///
  /// In en, this message translates to:
  /// **'Exit Code: {exitCode}'**
  String exitCode(Object exitCode);

  /// No description provided for @output.
  ///
  /// In en, this message translates to:
  /// **'Output:'**
  String get output;

  /// No description provided for @error2.
  ///
  /// In en, this message translates to:
  /// **'Error:'**
  String get error2;

  /// No description provided for @noProjectOpen2.
  ///
  /// In en, this message translates to:
  /// **'No Project Open'**
  String get noProjectOpen2;

  /// No description provided for @runningFlutterRequiresAnOpenProject.
  ///
  /// In en, this message translates to:
  /// **'Running Flutter requires an open project.\n\nPlease open a project folder via the Explorer.'**
  String get runningFlutterRequiresAnOpenProject;

  /// No description provided for @preparingProjectEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Preparing project environment...'**
  String get preparingProjectEnvironment;

  /// No description provided for @noDefinitionFound.
  ///
  /// In en, this message translates to:
  /// **'No definition found'**
  String get noDefinitionFound;

  /// No description provided for @placeCursorOnASymbolTo.
  ///
  /// In en, this message translates to:
  /// **'Place cursor on a symbol to rename.'**
  String get placeCursorOnASymbolTo;

  /// No description provided for @newName.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get newName;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @renameFailedOrSymbolNotFound.
  ///
  /// In en, this message translates to:
  /// **'Rename failed or symbol not found.'**
  String get renameFailedOrSymbolNotFound;

  /// No description provided for @renamedToEditsInFiles.
  ///
  /// In en, this message translates to:
  /// **'Renamed to \"{result}\" ({editsApplied} edits in {filesChanged} files)'**
  String renamedToEditsInFiles(
      Object result, Object editsApplied, Object filesChanged);

  /// No description provided for @renamedTo.
  ///
  /// In en, this message translates to:
  /// **'Renamed to \"{result}\"'**
  String renamedTo(Object result);

  /// No description provided for @thisIsASimulatedAiResponse.
  ///
  /// In en, this message translates to:
  /// **'This is a simulated AI response.\nYou said: \"{message}\"\n\nI can help you write code, explain code or debug.'**
  String thisIsASimulatedAiResponse(Object message);

  /// No description provided for @hiIMYourAiCoding.
  ///
  /// In en, this message translates to:
  /// **'Hi! I\'m your AI coding assistant. How can I help you?'**
  String get hiIMYourAiCoding;

  /// No description provided for @anErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred: {error}'**
  String anErrorOccurred(Object error);

  /// No description provided for @aiAssistant2.
  ///
  /// In en, this message translates to:
  /// **'AI ASSISTANT'**
  String get aiAssistant2;

  /// No description provided for @clearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear Chat'**
  String get clearChat;

  /// No description provided for @askAiAnything.
  ///
  /// In en, this message translates to:
  /// **'Ask AI anything...'**
  String get askAiAnything;

  /// No description provided for @runningSystemCheck.
  ///
  /// In en, this message translates to:
  /// **'Running System Check...'**
  String get runningSystemCheck;

  /// No description provided for @allTestsFinished.
  ///
  /// In en, this message translates to:
  /// **'\n🎉 All tests finished!'**
  String get allTestsFinished;

  /// No description provided for @testFailed.
  ///
  /// In en, this message translates to:
  /// **'❌ Test failed: {error}'**
  String testFailed(Object error);

  /// No description provided for @test1TermuxbridgeBasics.
  ///
  /// In en, this message translates to:
  /// **'\n[Test 1] TermuxBridge basics'**
  String get test1TermuxbridgeBasics;

  /// No description provided for @checkingTermuxInstallation.
  ///
  /// In en, this message translates to:
  /// **'📱 Checking Termux installation...'**
  String get checkingTermuxInstallation;

  /// No description provided for @termuxIsInstalled.
  ///
  /// In en, this message translates to:
  /// **'✅ Termux is installed'**
  String get termuxIsInstalled;

  /// No description provided for @termuxIsNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'❌ Termux is not installed'**
  String get termuxIsNotInstalled;

  /// No description provided for @gettingUid.
  ///
  /// In en, this message translates to:
  /// **'🔢 Getting UID...'**
  String get gettingUid;

  /// No description provided for @checkingExternalAppsPermission.
  ///
  /// In en, this message translates to:
  /// **'🔍 Checking external apps permission...'**
  String get checkingExternalAppsPermission;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'  Status: {status}'**
  String status(Object status);

  /// No description provided for @allowExternalAppsMustBeEnabled.
  ///
  /// In en, this message translates to:
  /// **'⚠️ allow-external-apps must be enabled'**
  String get allowExternalAppsMustBeEnabled;

  /// No description provided for @openingTermux.
  ///
  /// In en, this message translates to:
  /// **'📱 Opening Termux...'**
  String get openingTermux;

  /// No description provided for @enableAllowExternalAppsInThe.
  ///
  /// In en, this message translates to:
  /// **'💡 Enable \"Allow external apps\" in the Termux settings'**
  String get enableAllowExternalAppsInThe;

  /// No description provided for @waiting10Seconds.
  ///
  /// In en, this message translates to:
  /// **'⏳ Waiting 10 seconds...'**
  String get waiting10Seconds;

  /// No description provided for @runningWhoami.
  ///
  /// In en, this message translates to:
  /// **'👤 Running whoami...'**
  String get runningWhoami;

  /// No description provided for @whoamiFailedExitcode.
  ///
  /// In en, this message translates to:
  /// **'❌ whoami failed: exitCode={exitCode}'**
  String whoamiFailedExitcode(Object exitCode);

  /// No description provided for @test2AutomaticSshSetup.
  ///
  /// In en, this message translates to:
  /// **'\n[Test 2] Automatic SSH setup'**
  String get test2AutomaticSshSetup;

  /// No description provided for @runningSetuptermuxssh.
  ///
  /// In en, this message translates to:
  /// **'⚙️ Running setupTermuxSSH...'**
  String get runningSetuptermuxssh;

  /// No description provided for @sshSetUp.
  ///
  /// In en, this message translates to:
  /// **'✅ SSH set up'**
  String get sshSetUp;

  /// No description provided for @automaticSetupFailedTryingManualCommands.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Automatic setup failed, trying manual commands...'**
  String get automaticSetupFailedTryingManualCommands;

  /// No description provided for @installingOpenssh.
  ///
  /// In en, this message translates to:
  /// **'📦 Installing openssh...'**
  String get installingOpenssh;

  /// No description provided for @installed.
  ///
  /// In en, this message translates to:
  /// **'  ✓ Installed'**
  String get installed;

  /// No description provided for @installationFailed.
  ///
  /// In en, this message translates to:
  /// **'  ✗ Installation failed'**
  String get installationFailed;

  /// No description provided for @startingSshd.
  ///
  /// In en, this message translates to:
  /// **'🔐 Starting sshd...'**
  String get startingSshd;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'  ✓ Started'**
  String get started;

  /// No description provided for @startFailed.
  ///
  /// In en, this message translates to:
  /// **'  ✗ Start failed'**
  String get startFailed;

  /// No description provided for @waiting5SecondsForSshdTo.
  ///
  /// In en, this message translates to:
  /// **'⏳ Waiting 5 seconds for sshd to get ready...'**
  String get waiting5SecondsForSshdTo;

  /// No description provided for @test3SshConnection.
  ///
  /// In en, this message translates to:
  /// **'\n[Test 3] SSH connection'**
  String get test3SshConnection;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'🔐 Connecting...'**
  String get connecting;

  /// No description provided for @sshConnected.
  ///
  /// In en, this message translates to:
  /// **'✅ SSH connected!'**
  String get sshConnected;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'  User: {trim}'**
  String user(Object trim);

  /// No description provided for @sshConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'❌ SSH connection failed'**
  String get sshConnectionFailed;

  /// No description provided for @sshError.
  ///
  /// In en, this message translates to:
  /// **'❌ SSH error: {error}'**
  String sshError(Object error);

  /// No description provided for @diagnosing.
  ///
  /// In en, this message translates to:
  /// **'🔍 Diagnosing...'**
  String get diagnosing;

  /// No description provided for @restartingSshdAndRetrying.
  ///
  /// In en, this message translates to:
  /// **'🔄 Restarting sshd and retrying...'**
  String get restartingSshdAndRetrying;

  /// No description provided for @retrySucceeded.
  ///
  /// In en, this message translates to:
  /// **'✅ Retry succeeded'**
  String get retrySucceeded;

  /// No description provided for @retryFailed.
  ///
  /// In en, this message translates to:
  /// **'❌ Retry failed'**
  String get retryFailed;

  /// No description provided for @test4CommandExecution.
  ///
  /// In en, this message translates to:
  /// **'\n[Test 4] Command execution'**
  String get test4CommandExecution;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'  ❌ Failed'**
  String get failed;

  /// No description provided for @pwdFailed.
  ///
  /// In en, this message translates to:
  /// **'  ❌ pwd failed'**
  String get pwdFailed;

  /// No description provided for @n3FileOperations.
  ///
  /// In en, this message translates to:
  /// **'3️⃣ File operations:'**
  String get n3FileOperations;

  /// No description provided for @writeReadDeleteSucceeded.
  ///
  /// In en, this message translates to:
  /// **'  ✅ Write/read/delete succeeded'**
  String get writeReadDeleteSucceeded;

  /// No description provided for @fileOperationsFailed.
  ///
  /// In en, this message translates to:
  /// **'  ❌ File operations failed'**
  String get fileOperationsFailed;

  /// No description provided for @termuxCoreServiceTests.
  ///
  /// In en, this message translates to:
  /// **'Termux core service tests'**
  String get termuxCoreServiceTests;

  /// No description provided for @testsRunning.
  ///
  /// In en, this message translates to:
  /// **'Tests running...'**
  String get testsRunning;

  /// No description provided for @runAllTests.
  ///
  /// In en, this message translates to:
  /// **'Run all tests'**
  String get runAllTests;

  /// No description provided for @termuxTests.
  ///
  /// In en, this message translates to:
  /// **'Termux tests'**
  String get termuxTests;

  /// No description provided for @termuxDebug.
  ///
  /// In en, this message translates to:
  /// **'🔧 Termux Debug'**
  String get termuxDebug;

  /// No description provided for @clearResults.
  ///
  /// In en, this message translates to:
  /// **'Clear results'**
  String get clearResults;

  /// No description provided for @enterCustomCommand.
  ///
  /// In en, this message translates to:
  /// **'Enter custom command...'**
  String get enterCustomCommand;

  /// No description provided for @output2.
  ///
  /// In en, this message translates to:
  /// **'📤 Output:'**
  String get output2;

  /// No description provided for @tapInTheTopRightTo.
  ///
  /// In en, this message translates to:
  /// **'Tap ▶ in the top right to run all tests\nor enter a custom command'**
  String get tapInTheTopRightTo;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running...'**
  String get running;

  /// No description provided for @n1TermuxInstallationCheck.
  ///
  /// In en, this message translates to:
  /// **'1. Termux installation check'**
  String get n1TermuxInstallationCheck;

  /// No description provided for @installed2.
  ///
  /// In en, this message translates to:
  /// **'✅ Installed'**
  String get installed2;

  /// No description provided for @notInstalled.
  ///
  /// In en, this message translates to:
  /// **'❌ Not installed'**
  String get notInstalled;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'✅ Enabled'**
  String get enabled;

  /// No description provided for @notEnabled.
  ///
  /// In en, this message translates to:
  /// **'❌ Not enabled ({status})'**
  String notEnabled(Object status);

  /// No description provided for @n3OverlayPermission.
  ///
  /// In en, this message translates to:
  /// **'3. Overlay permission'**
  String get n3OverlayPermission;

  /// No description provided for @granted.
  ///
  /// In en, this message translates to:
  /// **'✅ Granted'**
  String get granted;

  /// No description provided for @notGranted.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Not granted'**
  String get notGranted;

  /// No description provided for @n4TermuxEnvironmentVariables.
  ///
  /// In en, this message translates to:
  /// **'4. Termux environment variables'**
  String get n4TermuxEnvironmentVariables;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'✅ OK'**
  String get ok;

  /// No description provided for @problem.
  ///
  /// In en, this message translates to:
  /// **'❌ Problem'**
  String get problem;

  /// No description provided for @n5SshServiceStatus.
  ///
  /// In en, this message translates to:
  /// **'5. SSH service status'**
  String get n5SshServiceStatus;

  /// No description provided for @running2.
  ///
  /// In en, this message translates to:
  /// **'✅ Running'**
  String get running2;

  /// No description provided for @notStarted.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Not started'**
  String get notStarted;

  /// No description provided for @n6BasicCommandEcho.
  ///
  /// In en, this message translates to:
  /// **'6. Basic command (echo)'**
  String get n6BasicCommandEcho;

  /// No description provided for @success2.
  ///
  /// In en, this message translates to:
  /// **'✅ Success'**
  String get success2;

  /// No description provided for @failedExit.
  ///
  /// In en, this message translates to:
  /// **'❌ Failed (exit {exitCode})'**
  String failedExit(Object exitCode);

  /// No description provided for @n7FileSystemLs.
  ///
  /// In en, this message translates to:
  /// **'7. File system (ls)'**
  String get n7FileSystemLs;

  /// No description provided for @failed2.
  ///
  /// In en, this message translates to:
  /// **'❌ Failed'**
  String get failed2;

  /// No description provided for @n8PathCheck.
  ///
  /// In en, this message translates to:
  /// **'8. PATH check'**
  String get n8PathCheck;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'✅ Correct'**
  String get correct;

  /// No description provided for @possiblyWrong.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Possibly wrong'**
  String get possiblyWrong;

  /// No description provided for @n9FlutterInstallation.
  ///
  /// In en, this message translates to:
  /// **'9. Flutter installation'**
  String get n9FlutterInstallation;

  /// No description provided for @notInstalled2.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Not installed'**
  String get notInstalled2;

  /// No description provided for @exception.
  ///
  /// In en, this message translates to:
  /// **'❌ Exception'**
  String get exception;

  /// No description provided for @pleaseOpenAProjectFirst.
  ///
  /// In en, this message translates to:
  /// **'Please open a project first'**
  String get pleaseOpenAProjectFirst;

  /// No description provided for @restartSession.
  ///
  /// In en, this message translates to:
  /// **'Restart Session'**
  String get restartSession;

  /// No description provided for @noActiveSession.
  ///
  /// In en, this message translates to:
  /// **'No active session'**
  String get noActiveSession;

  /// No description provided for @newSession.
  ///
  /// In en, this message translates to:
  /// **'New Session'**
  String get newSession;

  /// No description provided for @retryConnection.
  ///
  /// In en, this message translates to:
  /// **'Retry Connection'**
  String get retryConnection;

  /// No description provided for @termuxNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Termux Not Installed'**
  String get termuxNotInstalled;

  /// No description provided for @thisIdeRequiresTermuxToProvide.
  ///
  /// In en, this message translates to:
  /// **'This IDE requires Termux to provide a Linux environment.'**
  String get thisIdeRequiresTermuxToProvide;

  /// No description provided for @installTermuxFDroid.
  ///
  /// In en, this message translates to:
  /// **'Install Termux (F-Droid)'**
  String get installTermuxFDroid;

  /// No description provided for @iHaveInstalledItRetry.
  ///
  /// In en, this message translates to:
  /// **'I have installed it, Retry'**
  String get iHaveInstalledItRetry;

  /// No description provided for @explorer2.
  ///
  /// In en, this message translates to:
  /// **'EXPLORER'**
  String get explorer2;

  /// No description provided for @noFolderOpened.
  ///
  /// In en, this message translates to:
  /// **'No folder opened'**
  String get noFolderOpened;

  /// No description provided for @noFiles.
  ///
  /// In en, this message translates to:
  /// **'No files'**
  String get noFiles;

  /// No description provided for @newFile.
  ///
  /// In en, this message translates to:
  /// **'New File'**
  String get newFile;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New Folder'**
  String get newFolder;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @areYouSureYouWantTo.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{item}\"?'**
  String areYouSureYouWantTo(Object item);

  /// No description provided for @failedToOpenFolderBrowser.
  ///
  /// In en, this message translates to:
  /// **'Failed to open folder browser: {error}'**
  String failedToOpenFolderBrowser(Object error);

  /// No description provided for @fixPermissions.
  ///
  /// In en, this message translates to:
  /// **'Fix Permissions'**
  String get fixPermissions;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @selectProjectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select Project Folder'**
  String get selectProjectFolder;

  /// No description provided for @goUp.
  ///
  /// In en, this message translates to:
  /// **'Go up'**
  String get goUp;

  /// No description provided for @noSubdirectories.
  ///
  /// In en, this message translates to:
  /// **'No subdirectories'**
  String get noSubdirectories;

  /// No description provided for @selectThisFolder.
  ///
  /// In en, this message translates to:
  /// **'Select This Folder'**
  String get selectThisFolder;

  /// No description provided for @xiaomiRedmiPoco.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi/Redmi/POCO'**
  String get xiaomiRedmiPoco;

  /// No description provided for @turnOffBatterySaverChooseNo.
  ///
  /// In en, this message translates to:
  /// **'Turn off \"Battery saver\" – choose \"No restrictions\"'**
  String get turnOffBatterySaverChooseNo;

  /// No description provided for @enableAutostart.
  ///
  /// In en, this message translates to:
  /// **'Enable \"Autostart\"'**
  String get enableAutostart;

  /// No description provided for @lockTermuxInTheRecentApps.
  ///
  /// In en, this message translates to:
  /// **'Lock Termux in the recent apps list (drag down)'**
  String get lockTermuxInTheRecentApps;

  /// No description provided for @settingsBatteryPerformanceScenarioSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery & performance → Scenario settings'**
  String get settingsBatteryPerformanceScenarioSettings;

  /// No description provided for @huaweiHonor.
  ///
  /// In en, this message translates to:
  /// **'Huawei/Honor'**
  String get huaweiHonor;

  /// No description provided for @findTermuxSwitchToManageManually.
  ///
  /// In en, this message translates to:
  /// **'Find Termux → switch to \"Manage manually\"'**
  String get findTermuxSwitchToManageManually;

  /// No description provided for @enableAllThreeOptionsAutoLaunch.
  ///
  /// In en, this message translates to:
  /// **'Enable all three options (auto-launch, secondary launch, run in background)'**
  String get enableAllThreeOptionsAutoLaunch;

  /// No description provided for @settingsBatteryAppLaunchAllowTermux.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → App launch → allow Termux to run in background'**
  String get settingsBatteryAppLaunchAllowTermux;

  /// No description provided for @settingsBatteryAppLaunch.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → App launch'**
  String get settingsBatteryAppLaunch;

  /// No description provided for @turnOffOptimizeBatteryUsageFor.
  ///
  /// In en, this message translates to:
  /// **'Turn off \"Optimize battery usage\" for Termux'**
  String get turnOffOptimizeBatteryUsageFor;

  /// No description provided for @settingsAppsTermuxBattery.
  ///
  /// In en, this message translates to:
  /// **'Settings → Apps → Termux → Battery'**
  String get settingsAppsTermuxBattery;

  /// No description provided for @chooseAllowBackgroundActivity.
  ///
  /// In en, this message translates to:
  /// **'Choose \"Allow background activity\"'**
  String get chooseAllowBackgroundActivity;

  /// No description provided for @settingsBattery.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery'**
  String get settingsBattery;

  /// No description provided for @samsung.
  ///
  /// In en, this message translates to:
  /// **'Samsung'**
  String get samsung;

  /// No description provided for @backgroundUsageLimitsNeverSleepingApps.
  ///
  /// In en, this message translates to:
  /// **'Background usage limits → \"Never sleeping apps\"'**
  String get backgroundUsageLimitsNeverSleepingApps;

  /// No description provided for @addTermux.
  ///
  /// In en, this message translates to:
  /// **'Add Termux'**
  String get addTermux;

  /// No description provided for @optionalTurnOffAutoOptimization.
  ///
  /// In en, this message translates to:
  /// **'(Optional) Turn off \"Auto optimization\"'**
  String get optionalTurnOffAutoOptimization;

  /// No description provided for @setTermuxToAllow.
  ///
  /// In en, this message translates to:
  /// **'Set Termux to \"Allow\"'**
  String get setTermuxToAllow;

  /// No description provided for @settingsBatteryHighPowerConsumption.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → High power consumption'**
  String get settingsBatteryHighPowerConsumption;

  /// No description provided for @autostartManagerEnableTermux.
  ///
  /// In en, this message translates to:
  /// **'Autostart manager → enable Termux'**
  String get autostartManagerEnableTermux;

  /// No description provided for @chooseUnrestricted.
  ///
  /// In en, this message translates to:
  /// **'Choose \"Unrestricted\"'**
  String get chooseUnrestricted;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @chooseUnrestrictedOrDonTOptimize.
  ///
  /// In en, this message translates to:
  /// **'Choose \"Unrestricted\" or \"Don\'t optimize\"'**
  String get chooseUnrestrictedOrDonTOptimize;

  /// No description provided for @theAndroid12PhantomProcessKiller.
  ///
  /// In en, this message translates to:
  /// **'\nThe Android 12+ \"Phantom Process Killer\" is terminating Termux processes.\n\nHow to fix:\n\nOption 1: Developer options (recommended)\n1. Settings → About phone → tap \"Build number\" 7 times to enable developer options\n2. Settings → Developer options → disable child process restrictions\n\nOption 2: ADB command (requires a computer)\n\$ adb shell \"settings put global settings_enable_monitor_phantom_procs false\"\n\nOption 3: Keep Termux in the foreground\nRun the termux-wake-lock command\n'**
  String get theAndroid12PhantomProcessKiller;

  /// No description provided for @x11EnvironmentSetup.
  ///
  /// In en, this message translates to:
  /// **'X11 environment setup'**
  String get x11EnvironmentSetup;

  /// No description provided for @step1InstallX11InTermux.
  ///
  /// In en, this message translates to:
  /// **'Step 1: Install X11 in Termux'**
  String get step1InstallX11InTermux;

  /// No description provided for @runTheFollowingCommandsInThe.
  ///
  /// In en, this message translates to:
  /// **'Run the following commands in the Termux terminal:'**
  String get runTheFollowingCommandsInThe;

  /// No description provided for @step2InstallTheTermuxX11.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Install the Termux:X11 app'**
  String get step2InstallTheTermuxX11;

  /// No description provided for @downloadAndInstallTheTermuxX11.
  ///
  /// In en, this message translates to:
  /// **'Download and install the Termux:X11 Android app from GitHub:'**
  String get downloadAndInstallTheTermuxX11;

  /// No description provided for @x11IsInstalledButTheService.
  ///
  /// In en, this message translates to:
  /// **'X11 is installed, but the service is not running'**
  String get x11IsInstalledButTheService;

  /// No description provided for @pleaseDoTheFollowing.
  ///
  /// In en, this message translates to:
  /// **'Please do the following:'**
  String get pleaseDoTheFollowing;

  /// No description provided for @openTheTermuxX11App.
  ///
  /// In en, this message translates to:
  /// **'Open the Termux:X11 app'**
  String get openTheTermuxX11App;

  /// No description provided for @runInTermux.
  ///
  /// In en, this message translates to:
  /// **'Run in Termux:'**
  String get runInTermux;

  /// No description provided for @returnToTheIdeAndRun.
  ///
  /// In en, this message translates to:
  /// **'Return to the IDE and run again'**
  String get returnToTheIdeAndRun;

  /// No description provided for @tryStartingX11.
  ///
  /// In en, this message translates to:
  /// **'Try starting X11'**
  String get tryStartingX11;

  /// No description provided for @iHaveInstalledIt.
  ///
  /// In en, this message translates to:
  /// **'I have installed it'**
  String get iHaveInstalledIt;

  /// No description provided for @startingX11Service.
  ///
  /// In en, this message translates to:
  /// **'Starting X11 service...'**
  String get startingX11Service;

  /// No description provided for @x11ServiceStarted.
  ///
  /// In en, this message translates to:
  /// **'X11 service started!'**
  String get x11ServiceStarted;

  /// No description provided for @startFailedPleaseOpenTheTermux.
  ///
  /// In en, this message translates to:
  /// **'Start failed. Please open the Termux:X11 app manually.'**
  String get startFailedPleaseOpenTheTermux;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @sshConnectionFailed2.
  ///
  /// In en, this message translates to:
  /// **'SSH connection failed'**
  String get sshConnectionFailed2;

  /// No description provided for @anUnknownConnectionErrorOccurredPlease.
  ///
  /// In en, this message translates to:
  /// **'An unknown connection error occurred. Please try the following steps:'**
  String get anUnknownConnectionErrorOccurredPlease;

  /// No description provided for @authenticationFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed'**
  String get authenticationFailed;

  /// No description provided for @termuxMayNotBeFullyConfigured.
  ///
  /// In en, this message translates to:
  /// **'Termux may not be fully configured (e.g. password authentication is disabled).\nYou can try the \"Auto fix\" or set it up manually:'**
  String get termuxMayNotBeFullyConfigured;

  /// No description provided for @recommendedFixConfigurationAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Recommended: fix configuration automatically'**
  String get recommendedFixConfigurationAutomatically;

  /// No description provided for @theIdeWillAutomaticallyTryTo.
  ///
  /// In en, this message translates to:
  /// **' The IDE will automatically try to:\n • enable password authentication in sshd_config\n • reset the password to \"termux\"\n • restart the SSH service'**
  String get theIdeWillAutomaticallyTryTo;

  /// No description provided for @fixingSshConfigurationWatchForTermux.
  ///
  /// In en, this message translates to:
  /// **'Fixing SSH configuration... watch for Termux permission requests'**
  String get fixingSshConfigurationWatchForTermux;

  /// No description provided for @runAutoFix.
  ///
  /// In en, this message translates to:
  /// **'Run auto fix'**
  String get runAutoFix;

  /// No description provided for @orTroubleshootManually.
  ///
  /// In en, this message translates to:
  /// **'Or troubleshoot manually:'**
  String get orTroubleshootManually;

  /// No description provided for @checkUsername.
  ///
  /// In en, this message translates to:
  /// **'Check username'**
  String get checkUsername;

  /// No description provided for @runWhoamiInTermuxIfIt.
  ///
  /// In en, this message translates to:
  /// **'Run whoami in Termux (if it differs from the detected value, enter it below)'**
  String get runWhoamiInTermuxIfIt;

  /// No description provided for @connectionRefused.
  ///
  /// In en, this message translates to:
  /// **'Connection refused'**
  String get connectionRefused;

  /// No description provided for @theTermuxSshServiceSshdMay.
  ///
  /// In en, this message translates to:
  /// **'The Termux SSH service (sshd) may not be running.\nFollow these steps to start it:'**
  String get theTermuxSshServiceSshdMay;

  /// No description provided for @openTermux.
  ///
  /// In en, this message translates to:
  /// **'Open Termux'**
  String get openTermux;

  /// No description provided for @tapTheButtonBelowToOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to open the Termux terminal'**
  String get tapTheButtonBelowToOpen;

  /// No description provided for @startSshd.
  ///
  /// In en, this message translates to:
  /// **'Start SSHD'**
  String get startSshd;

  /// No description provided for @typeTheSshdCommandAndPress.
  ///
  /// In en, this message translates to:
  /// **'Type the sshd command and press Enter'**
  String get typeTheSshdCommandAndPress;

  /// No description provided for @checkTheService.
  ///
  /// In en, this message translates to:
  /// **'Check the service'**
  String get checkTheService;

  /// No description provided for @ifTheCommandIsNotFound.
  ///
  /// In en, this message translates to:
  /// **'If the command is not found, install it with pkg install openssh'**
  String get ifTheCommandIsNotFound;

  /// No description provided for @networkUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Network unreachable'**
  String get networkUnreachable;

  /// No description provided for @cannotConnectToTermuxMakeSure.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to Termux. Make sure Termux is running in the background.\nTry waking Termux up:'**
  String get cannotConnectToTermuxMakeSure;

  /// No description provided for @tapTheButtonBelowAndMake.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below and make sure the Termux window is open'**
  String get tapTheButtonBelowAndMake;

  /// No description provided for @preventSleep.
  ///
  /// In en, this message translates to:
  /// **'Prevent sleep'**
  String get preventSleep;

  /// No description provided for @tapAcquireWakelockInTheTermux.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Acquire wakelock\" in the Termux notification'**
  String get tapAcquireWakelockInTheTermux;

  /// No description provided for @ifThisIsYourFirstTime.
  ///
  /// In en, this message translates to:
  /// **'If this is your first time, or the steps above did not help, run the full repair command:'**
  String get ifThisIsYourFirstTime;

  /// No description provided for @runTheFullRepairCommand.
  ///
  /// In en, this message translates to:
  /// **'Run the full repair command'**
  String get runTheFullRepairCommand;

  /// No description provided for @copyAndPasteTheFollowingCommand.
  ///
  /// In en, this message translates to:
  /// **'Copy and paste the following command (set the password to termux):'**
  String get copyAndPasteTheFollowingCommand;

  /// No description provided for @commandCopied.
  ///
  /// In en, this message translates to:
  /// **'Command copied'**
  String get commandCopied;

  /// No description provided for @copyCommand.
  ///
  /// In en, this message translates to:
  /// **'Copy command'**
  String get copyCommand;

  /// No description provided for @permissionSetup.
  ///
  /// In en, this message translates to:
  /// **'Permission setup'**
  String get permissionSetup;

  /// No description provided for @retryConnection2.
  ///
  /// In en, this message translates to:
  /// **'Retry connection'**
  String get retryConnection2;

  /// No description provided for @enterUsernameManuallyOptional.
  ///
  /// In en, this message translates to:
  /// **'Enter username manually (optional)'**
  String get enterUsernameManuallyOptional;

  /// No description provided for @eGU0A1192.
  ///
  /// In en, this message translates to:
  /// **'e.g. u0_a1192'**
  String get eGU0A1192;

  /// No description provided for @usernameSavedRetryingConnection.
  ///
  /// In en, this message translates to:
  /// **'Username saved: {username}, retrying connection...'**
  String usernameSavedRetryingConnection(Object username);

  /// No description provided for @saveAndRetry.
  ///
  /// In en, this message translates to:
  /// **'Save and retry'**
  String get saveAndRetry;

  /// No description provided for @connectionOk.
  ///
  /// In en, this message translates to:
  /// **'Connection OK'**
  String get connectionOk;

  /// No description provided for @termuxNotInstalled2.
  ///
  /// In en, this message translates to:
  /// **'Termux not installed'**
  String get termuxNotInstalled2;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get permissionDenied;

  /// No description provided for @sshServiceNotRunning.
  ///
  /// In en, this message translates to:
  /// **'SSH service not running'**
  String get sshServiceNotRunning;

  /// No description provided for @passwordAuthenticationFailed.
  ///
  /// In en, this message translates to:
  /// **'Password authentication failed'**
  String get passwordAuthenticationFailed;

  /// No description provided for @connectionTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out'**
  String get connectionTimedOut;

  /// No description provided for @phantomProcessKillerProcessTerminated.
  ///
  /// In en, this message translates to:
  /// **'Phantom Process Killer (process terminated)'**
  String get phantomProcessKillerProcessTerminated;

  /// No description provided for @connectedToTheTermuxSshService.
  ///
  /// In en, this message translates to:
  /// **'Connected to the Termux SSH service.'**
  String get connectedToTheTermuxSshService;

  /// No description provided for @theIdeNeedsTheTermuxApp.
  ///
  /// In en, this message translates to:
  /// **'The IDE needs the Termux app to work. Please install Termux from F-Droid.'**
  String get theIdeNeedsTheTermuxApp;

  /// No description provided for @termuxDoesNotAllowExternalApps.
  ///
  /// In en, this message translates to:
  /// **'Termux does not allow external apps to run commands. This permission must be enabled in Termux.'**
  String get termuxDoesNotAllowExternalApps;

  /// No description provided for @theSshServiceSshdIsNot.
  ///
  /// In en, this message translates to:
  /// **'The SSH service (sshd) is not running in Termux. OpenSSH must be installed and the service started.'**
  String get theSshServiceSshdIsNot;

  /// No description provided for @theSshPasswordIsIncorrectThe.
  ///
  /// In en, this message translates to:
  /// **'The SSH password is incorrect. The IDE uses \"termux\" as the default password; please reset the password in Termux.'**
  String get theSshPasswordIsIncorrectThe;

  /// No description provided for @termuxMayBeAsleepOrNot.
  ///
  /// In en, this message translates to:
  /// **'Termux may be asleep or not running in the background. Please open Termux and acquire a WakeLock.'**
  String get termuxMayBeAsleepOrNot;

  /// No description provided for @theAndroid12PhantomProcessKiller2.
  ///
  /// In en, this message translates to:
  /// **'The Android 12+ Phantom Process Killer terminated the Termux process (signal 9). This feature must be disabled.'**
  String get theAndroid12PhantomProcessKiller2;

  /// No description provided for @anUnexpectedErrorOccurredCheckThe.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Check the detailed error message or try the full repair command.'**
  String get anUnexpectedErrorOccurredCheckThe;

  /// No description provided for @pleaseInstallTermuxFromFDroid.
  ///
  /// In en, this message translates to:
  /// **'# Please install Termux from F-Droid'**
  String get pleaseInstallTermuxFromFDroid;

  /// No description provided for @settingsDeveloperOptionsDisableChildProcess.
  ///
  /// In en, this message translates to:
  /// **'# Settings → Developer options → disable child process restrictions'**
  String get settingsDeveloperOptionsDisableChildProcess;

  /// No description provided for @search3.
  ///
  /// In en, this message translates to:
  /// **'SEARCH'**
  String get search3;

  /// No description provided for @includeExcludeFilter.
  ///
  /// In en, this message translates to:
  /// **'Include/Exclude Filter'**
  String get includeExcludeFilter;

  /// No description provided for @searchInFiles.
  ///
  /// In en, this message translates to:
  /// **'Search in files...'**
  String get searchInFiles;

  /// No description provided for @matchCaseCaseSensitive.
  ///
  /// In en, this message translates to:
  /// **'Match Case (Case Sensitive)'**
  String get matchCaseCaseSensitive;

  /// No description provided for @matchWholeWord.
  ///
  /// In en, this message translates to:
  /// **'Match Whole Word'**
  String get matchWholeWord;

  /// No description provided for @useRegularExpression.
  ///
  /// In en, this message translates to:
  /// **'Use Regular Expression'**
  String get useRegularExpression;

  /// No description provided for @filesToIncludeEGDart.
  ///
  /// In en, this message translates to:
  /// **'files to include (e.g. *.dart)'**
  String get filesToIncludeEGDart;

  /// No description provided for @filesToExcludeEGG.
  ///
  /// In en, this message translates to:
  /// **'files to exclude (e.g. *.g.dart)'**
  String get filesToExcludeEGG;

  /// No description provided for @typeToSearchInFiles.
  ///
  /// In en, this message translates to:
  /// **'Type to search in files'**
  String get typeToSearchInFiles;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @noCommitHistoryFound.
  ///
  /// In en, this message translates to:
  /// **'No commit history found'**
  String get noCommitHistoryFound;

  /// No description provided for @copyHash.
  ///
  /// In en, this message translates to:
  /// **'Copy Hash'**
  String get copyHash;

  /// No description provided for @viewDiff.
  ///
  /// In en, this message translates to:
  /// **'View Diff'**
  String get viewDiff;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @copiedHash.
  ///
  /// In en, this message translates to:
  /// **'Copied hash: {shortHash}'**
  String copiedHash(Object shortHash);

  /// No description provided for @noProjectSelected.
  ///
  /// In en, this message translates to:
  /// **'No Project Selected'**
  String get noProjectSelected;

  /// No description provided for @openAProjectToSeeGit.
  ///
  /// In en, this message translates to:
  /// **'Open a project to see Git status'**
  String get openAProjectToSeeGit;

  /// No description provided for @localBranches.
  ///
  /// In en, this message translates to:
  /// **'LOCAL BRANCHES'**
  String get localBranches;

  /// No description provided for @remoteBranches.
  ///
  /// In en, this message translates to:
  /// **'REMOTE BRANCHES'**
  String get remoteBranches;

  /// No description provided for @newBranch.
  ///
  /// In en, this message translates to:
  /// **'New Branch...'**
  String get newBranch;

  /// No description provided for @pull.
  ///
  /// In en, this message translates to:
  /// **'Pull'**
  String get pull;

  /// No description provided for @push.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get push;

  /// No description provided for @changes.
  ///
  /// In en, this message translates to:
  /// **'CHANGES'**
  String get changes;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'HISTORY'**
  String get history;

  /// No description provided for @pulling.
  ///
  /// In en, this message translates to:
  /// **'Pulling...'**
  String get pulling;

  /// No description provided for @pulled.
  ///
  /// In en, this message translates to:
  /// **'Pulled: {stdout}'**
  String pulled(Object stdout);

  /// No description provided for @pullFailed.
  ///
  /// In en, this message translates to:
  /// **'Pull Failed: {stderr}'**
  String pullFailed(Object stderr);

  /// No description provided for @pushing.
  ///
  /// In en, this message translates to:
  /// **'Pushing...'**
  String get pushing;

  /// No description provided for @pushSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Push Successful'**
  String get pushSuccessful;

  /// No description provided for @pushFailed.
  ///
  /// In en, this message translates to:
  /// **'Push Failed: {stderr}'**
  String pushFailed(Object stderr);

  /// No description provided for @switchingTo.
  ///
  /// In en, this message translates to:
  /// **'Switching to {branch}...'**
  String switchingTo(Object branch);

  /// No description provided for @nowOn.
  ///
  /// In en, this message translates to:
  /// **'Now on {branch}'**
  String nowOn(Object branch);

  /// No description provided for @checkoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Checkout Failed: {stderr}'**
  String checkoutFailed(Object stderr);

  /// No description provided for @createNewBranch.
  ///
  /// In en, this message translates to:
  /// **'Create New Branch'**
  String get createNewBranch;

  /// No description provided for @branchName.
  ///
  /// In en, this message translates to:
  /// **'Branch Name'**
  String get branchName;

  /// No description provided for @eGFeatureNewFeature.
  ///
  /// In en, this message translates to:
  /// **'e.g. feature/new-feature'**
  String get eGFeatureNewFeature;

  /// No description provided for @creatingBranch.
  ///
  /// In en, this message translates to:
  /// **'Creating branch {name}...'**
  String creatingBranch(Object name);

  /// No description provided for @nowOnBranch.
  ///
  /// In en, this message translates to:
  /// **'Now on branch {name}'**
  String nowOnBranch(Object name);

  /// No description provided for @createFailed.
  ///
  /// In en, this message translates to:
  /// **'Create Failed: {stderr}'**
  String createFailed(Object stderr);

  /// No description provided for @noChangesDetected.
  ///
  /// In en, this message translates to:
  /// **'No changes detected'**
  String get noChangesDetected;

  /// No description provided for @initializeRepo.
  ///
  /// In en, this message translates to:
  /// **'Initialize Repo'**
  String get initializeRepo;

  /// No description provided for @initGitRepo.
  ///
  /// In en, this message translates to:
  /// **'Init Git Repo?'**
  String get initGitRepo;

  /// No description provided for @initializeANewGitRepositoryIn.
  ///
  /// In en, this message translates to:
  /// **'Initialize a new git repository in this folder?'**
  String get initializeANewGitRepositoryIn;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes'**
  String get discardChanges;

  /// No description provided for @areYouSureYouWantTo2.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to discard changes in {path}?'**
  String areYouSureYouWantTo2(Object path);

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @messageCtrlEnterToCommit.
  ///
  /// In en, this message translates to:
  /// **'Message (Ctrl+Enter to commit)'**
  String get messageCtrlEnterToCommit;

  /// No description provided for @commit.
  ///
  /// In en, this message translates to:
  /// **'Commit'**
  String get commit;

  /// No description provided for @noStagedChanges.
  ///
  /// In en, this message translates to:
  /// **'No Staged Changes'**
  String get noStagedChanges;

  /// No description provided for @commitSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Commit successful'**
  String get commitSuccessful;

  /// No description provided for @commitFailed.
  ///
  /// In en, this message translates to:
  /// **'Commit Failed'**
  String get commitFailed;

  /// No description provided for @commitError.
  ///
  /// In en, this message translates to:
  /// **'Commit Error: {error}'**
  String commitError(Object error);

  /// No description provided for @httpsGithubComUserRepoGit.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/user/repo.git'**
  String get httpsGithubComUserRepoGit;

  /// No description provided for @repositoryUrl.
  ///
  /// In en, this message translates to:
  /// **'Repository URL'**
  String get repositoryUrl;

  /// No description provided for @willCloneTo.
  ///
  /// In en, this message translates to:
  /// **'Will clone to: {currentDirectoryProvider}'**
  String willCloneTo(Object currentDirectoryProvider);

  /// No description provided for @cloningRepository.
  ///
  /// In en, this message translates to:
  /// **'Cloning repository...'**
  String get cloningRepository;

  /// No description provided for @clonedTo.
  ///
  /// In en, this message translates to:
  /// **'Cloned to {clonedPath}'**
  String clonedTo(Object clonedPath);

  /// No description provided for @clone.
  ///
  /// In en, this message translates to:
  /// **'Clone'**
  String get clone;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSize;

  /// No description provided for @appTheme.
  ///
  /// In en, this message translates to:
  /// **'App theme'**
  String get appTheme;

  /// No description provided for @editorTheme.
  ///
  /// In en, this message translates to:
  /// **'Editor theme'**
  String get editorTheme;

  /// No description provided for @keyboardShortcuts2.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get keyboardShortcuts2;

  /// No description provided for @developerTools.
  ///
  /// In en, this message translates to:
  /// **'Developer tools'**
  String get developerTools;

  /// No description provided for @termuxDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Termux diagnostics'**
  String get termuxDiagnostics;

  /// No description provided for @testAllTermuxInteractions.
  ///
  /// In en, this message translates to:
  /// **'Test all Termux interactions'**
  String get testAllTermuxInteractions;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @saveFile2.
  ///
  /// In en, this message translates to:
  /// **'Save file'**
  String get saveFile2;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @quickOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Quick open file'**
  String get quickOpenFile;

  /// No description provided for @closeTab.
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get closeTab;

  /// No description provided for @newTerminal.
  ///
  /// In en, this message translates to:
  /// **'New terminal'**
  String get newTerminal;

  /// No description provided for @find.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get find;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @searchProject.
  ///
  /// In en, this message translates to:
  /// **'Search project'**
  String get searchProject;

  /// No description provided for @findAndReplace.
  ///
  /// In en, this message translates to:
  /// **'Find and replace'**
  String get findAndReplace;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @formatDocument2.
  ///
  /// In en, this message translates to:
  /// **'Format document'**
  String get formatDocument2;

  /// No description provided for @commandPalette2.
  ///
  /// In en, this message translates to:
  /// **'Command palette'**
  String get commandPalette2;

  /// No description provided for @navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigation;

  /// No description provided for @toggleSidebar.
  ///
  /// In en, this message translates to:
  /// **'Toggle sidebar'**
  String get toggleSidebar;

  /// No description provided for @goToDefinition2.
  ///
  /// In en, this message translates to:
  /// **'Go to definition'**
  String get goToDefinition2;

  /// No description provided for @findReferences2.
  ///
  /// In en, this message translates to:
  /// **'Find references'**
  String get findReferences2;

  /// No description provided for @runProject2.
  ///
  /// In en, this message translates to:
  /// **'Run project'**
  String get runProject2;

  /// No description provided for @debugBuild.
  ///
  /// In en, this message translates to:
  /// **'Debug & build'**
  String get debugBuild;

  /// No description provided for @toggleBreakpoint.
  ///
  /// In en, this message translates to:
  /// **'Toggle breakpoint'**
  String get toggleBreakpoint;

  /// No description provided for @cancelClose.
  ///
  /// In en, this message translates to:
  /// **'Cancel / close'**
  String get cancelClose;

  /// No description provided for @searchShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Search shortcuts...'**
  String get searchShortcuts;

  /// No description provided for @noMatchingShortcutsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching shortcuts found'**
  String get noMatchingShortcutsFound;

  /// No description provided for @projectHealth2.
  ///
  /// In en, this message translates to:
  /// **'PROJECT HEALTH'**
  String get projectHealth2;

  /// No description provided for @refreshAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Refresh Analysis'**
  String get refreshAnalysis;

  /// No description provided for @openAProjectToSeeAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Open a project to see analysis'**
  String get openAProjectToSeeAnalysis;

  /// No description provided for @complexFilesRefactorCandidates.
  ///
  /// In en, this message translates to:
  /// **'Complex Files (Refactor Candidates)'**
  String get complexFilesRefactorCandidates;

  /// No description provided for @maintainabilityScore.
  ///
  /// In en, this message translates to:
  /// **'Maintainability Score'**
  String get maintainabilityScore;

  /// No description provided for @lines.
  ///
  /// In en, this message translates to:
  /// **'{loc} lines'**
  String lines(Object loc);

  /// No description provided for @establishingSshConnection.
  ///
  /// In en, this message translates to:
  /// **'Establishing SSH connection...\n'**
  String get establishingSshConnection;

  /// No description provided for @sshConnectionFailedCannotContinueInstalling.
  ///
  /// In en, this message translates to:
  /// **'{installLog}SSH connection failed: {error}\nCannot continue installing X11.\n'**
  String sshConnectionFailedCannotContinueInstalling(
      Object installLog, Object error);

  /// No description provided for @installingTheX11GraphicalEnvironmentThis.
  ///
  /// In en, this message translates to:
  /// **'Installing the X11 graphical environment...\nThis installs several packages, please wait.\n\n'**
  String get installingTheX11GraphicalEnvironmentThis;

  /// No description provided for @enablingTheX11Repository.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Enabling the X11 repository...\n'**
  String enablingTheX11Repository(Object installLog);

  /// No description provided for @checkingAndRepairingPackageDependenciesApt.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Checking and repairing package dependencies (apt --fix-broken)...\n'**
  String checkingAndRepairingPackageDependenciesApt(Object installLog);

  /// No description provided for @installingTermuxX11NightlyAndPulseaudio.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Installing termux-x11-nightly and pulseaudio...\n'**
  String installingTermuxX11NightlyAndPulseaudio(Object installLog);

  /// No description provided for @installationFailed2.
  ///
  /// In en, this message translates to:
  /// **'Installation failed: {stderr}'**
  String installationFailed2(Object stderr);

  /// No description provided for @settingEnvironmentVariablesBashrc.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Setting environment variables (.bashrc)...\n'**
  String settingEnvironmentVariablesBashrc(Object installLog);

  /// No description provided for @addedDisplayAndTmpdirSettingsTo.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Added DISPLAY and TMPDIR settings to .bashrc\n'**
  String addedDisplayAndTmpdirSettingsTo(Object installLog);

  /// No description provided for @environmentVariablesAlreadyExistSkipping.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Environment variables already exist, skipping.\n'**
  String environmentVariablesAlreadyExistSkipping(Object installLog);

  /// No description provided for @x11InstallationCompleteRememberToInstall.
  ///
  /// In en, this message translates to:
  /// **'{installLog}X11 installation complete!\nRemember to install the Termux:X11 app on Android.\n'**
  String x11InstallationCompleteRememberToInstall(Object installLog);

  /// No description provided for @x11InstallationError.
  ///
  /// In en, this message translates to:
  /// **'{installLog}X11 installation error: {error}\n'**
  String x11InstallationError(Object installLog, Object error);

  /// No description provided for @sshConnectionFailedTryingToInstall.
  ///
  /// In en, this message translates to:
  /// **'{installLog}SSH connection failed: {error}\nTrying to install via Bridge...\n'**
  String sshConnectionFailedTryingToInstall(Object installLog, Object error);

  /// No description provided for @initializingInstallerPleaseDoNotClose.
  ///
  /// In en, this message translates to:
  /// **'Initializing installer...\nPlease do not close the app.\n\n'**
  String get initializingInstallerPleaseDoNotClose;

  /// No description provided for @downloadingInstallScript.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Downloading install script...\n'**
  String downloadingInstallScript(Object installLog);

  /// No description provided for @downloadFailedCode.
  ///
  /// In en, this message translates to:
  /// **'Download failed (Code {exitCode}): {stderr}\n{downloadResult}'**
  String downloadFailedCode(
      Object exitCode, Object stderr, Object downloadResult);

  /// No description provided for @downloadCompleteSettingExecutePermission.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Download complete, setting execute permission...\n'**
  String downloadCompleteSettingExecutePermission(Object installLog);

  /// No description provided for @repairingDependenciesAndInstallingTermuxTools.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Repairing dependencies and installing termux-tools...\n'**
  String repairingDependenciesAndInstallingTermuxTools(Object installLog);

  /// No description provided for @runningInstallScriptThisMayTake.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Running install script...\nThis may take 5-10 minutes.\n'**
  String runningInstallScriptThisMayTake(Object installLog);

  /// No description provided for @initializingInstallerPleaseDoNotClose2.
  ///
  /// In en, this message translates to:
  /// **'Initializing installer...\nPlease do not close the app.\n\nDownloading install script...\nDownload complete, setting execute permission...\nRunning install script...\nThis may take 5-10 minutes.\n{logResult}'**
  String initializingInstallerPleaseDoNotClose2(Object logResult);

  /// No description provided for @fixingExecutablePathsShebangsOfFlutter.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Fixing executable paths (shebangs) of Flutter and its SDK...\n'**
  String fixingExecutablePathsShebangsOfFlutter(Object installLog);

  /// No description provided for @installScriptFinishedFlutterIsReady.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Install script finished, Flutter is ready.\n'**
  String installScriptFinishedFlutterIsReady(Object installLog);

  /// No description provided for @installScriptFinishedButTheFlutter.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Install script finished, but the flutter command was not found.\nSee the log above for details.\n'**
  String installScriptFinishedButTheFlutter(Object installLog);

  /// No description provided for @errorDuringInstallation.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Error during installation: {error}\n'**
  String errorDuringInstallation(Object installLog, Object error);

  /// No description provided for @startingInstallScriptFallbackSwitchTo.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Starting install script (fallback)...\nSwitch to Termux to see the progress\n'**
  String startingInstallScriptFallbackSwitchTo(Object installLog);

  /// No description provided for @installCommandSentToTermuxCheck.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Install command sent to Termux\nCheck the Termux app to follow the progress\n'**
  String installCommandSentToTermuxCheck(Object installLog);

  /// No description provided for @sendingFailed.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Sending failed: {error}\n'**
  String sendingFailed(Object installLog, Object error);

  /// No description provided for @sshConnectionFailedPleaseCheckThe.
  ///
  /// In en, this message translates to:
  /// **'{installLog}SSH connection failed: {error}\nPlease check the connection settings first.\n'**
  String sshConnectionFailedPleaseCheckThe(Object installLog, Object error);

  /// No description provided for @updatingSystemPackagesAndInstallingGit.
  ///
  /// In en, this message translates to:
  /// **'Updating system packages and installing Git...\nThis may take a few minutes, please do not close the app.\n\n'**
  String get updatingSystemPackagesAndInstallingGit;

  /// No description provided for @runningPkgUpgradeYPkgInstall.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Running: pkg upgrade -y && pkg install git curl wget\n(config file overwrites are declined automatically to keep the defaults)\n\n'**
  String runningPkgUpgradeYPkgInstall(Object installLog);

  /// No description provided for @installationSuccessfulGitIsReadyThe.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Installation successful!\nGit is ready.\nThe system has been updated.\n'**
  String installationSuccessfulGitIsReadyThe(Object installLog);

  /// No description provided for @installationFailedCode.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Installation failed (Code {exitCode}):\n{stderr}\n{stdout}\n'**
  String installationFailedCode(
      Object installLog, Object exitCode, Object stderr, Object stdout);

  /// No description provided for @anErrorOccurred2.
  ///
  /// In en, this message translates to:
  /// **'{installLog}An error occurred: {error}\n'**
  String anErrorOccurred2(Object installLog, Object error);

  /// No description provided for @configuringTermuxPermissionsPleaseDoNot.
  ///
  /// In en, this message translates to:
  /// **'Configuring Termux permissions...\nPlease do not close the app.\n\n'**
  String get configuringTermuxPermissionsPleaseDoNot;

  /// No description provided for @tryingToConnect.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Trying to connect...\n'**
  String tryingToConnect(Object installLog);

  /// No description provided for @sshConnectionFailedCannotConfigureAutomatically.
  ///
  /// In en, this message translates to:
  /// **'{installLog}SSH connection failed, cannot configure automatically.\nPlease run the command manually.\n'**
  String sshConnectionFailedCannotConfigureAutomatically(Object installLog);

  /// No description provided for @sshConnectedWritingConfigFile.
  ///
  /// In en, this message translates to:
  /// **'{installLog}SSH connected, writing config file...\n'**
  String sshConnectedWritingConfigFile(Object installLog);

  /// No description provided for @configurationSuccessfulAllowExternalAppsIs.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Configuration successful!\nallow-external-apps is enabled.\nSettings reloaded.\n'**
  String configurationSuccessfulAllowExternalAppsIs(Object installLog);

  /// No description provided for @configurationFailedCode.
  ///
  /// In en, this message translates to:
  /// **'{installLog}Configuration failed (Code {exitCode}):\n{stderr}\n{stdout}\n'**
  String configurationFailedCode(
      Object installLog, Object exitCode, Object stderr, Object stdout);

  /// No description provided for @verifyingTermuxConnectionPermission.
  ///
  /// In en, this message translates to:
  /// **'Verifying Termux connection permission...\n'**
  String get verifyingTermuxConnectionPermission;

  /// No description provided for @connectionVerifiedPermissionsAreSetCorrectly.
  ///
  /// In en, this message translates to:
  /// **'{installLog}✅ Connection verified!\nPermissions are set correctly.\n'**
  String connectionVerifiedPermissionsAreSetCorrectly(Object installLog);

  /// No description provided for @verificationFailedMakeSureYouRan.
  ///
  /// In en, this message translates to:
  /// **'{installLog}❌ Verification failed.\nMake sure you ran the command manually and granted permission.\n'**
  String verificationFailedMakeSureYouRan(Object installLog);

  /// No description provided for @anErrorOccurredPermissionMayHave.
  ///
  /// In en, this message translates to:
  /// **'{installLog}❌ An error occurred (permission may have been denied):\nMake sure the app has the \"Run commands\" permission in Android settings.\n'**
  String anErrorOccurredPermissionMayHave(Object installLog);

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @authenticate.
  ///
  /// In en, this message translates to:
  /// **'Authenticate'**
  String get authenticate;

  /// No description provided for @getTerminal.
  ///
  /// In en, this message translates to:
  /// **'Get terminal'**
  String get getTerminal;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'✓ Connected'**
  String get connected;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get connectionFailed;

  /// No description provided for @openingSocketConnection.
  ///
  /// In en, this message translates to:
  /// **'Opening socket connection...'**
  String get openingSocketConnection;

  /// No description provided for @verifyingSshCredentials.
  ///
  /// In en, this message translates to:
  /// **'Verifying SSH credentials...'**
  String get verifyingSshCredentials;

  /// No description provided for @openingTerminalShell.
  ///
  /// In en, this message translates to:
  /// **'Opening terminal shell...'**
  String get openingTerminalShell;

  /// No description provided for @incompatibleTermuxVersion.
  ///
  /// In en, this message translates to:
  /// **'Incompatible Termux version'**
  String get incompatibleTermuxVersion;

  /// No description provided for @googlePlayVersionDetectedThisVersion.
  ///
  /// In en, this message translates to:
  /// **'Google Play version detected. This version is no longer maintained and does not support external commands.\nPlease uninstall it and use the GitHub or F-Droid version instead.'**
  String get googlePlayVersionDetectedThisVersion;

  /// No description provided for @downloadLatestGithub.
  ///
  /// In en, this message translates to:
  /// **'Download latest (GitHub)'**
  String get downloadLatestGithub;

  /// No description provided for @termuxInstalled.
  ///
  /// In en, this message translates to:
  /// **'Termux installed'**
  String get termuxInstalled;

  /// No description provided for @termuxAppDetected.
  ///
  /// In en, this message translates to:
  /// **'Termux app detected'**
  String get termuxAppDetected;

  /// No description provided for @pleaseInstallTheTermuxAppFirst.
  ///
  /// In en, this message translates to:
  /// **'Please install the Termux app first (GitHub or F-Droid version recommended)'**
  String get pleaseInstallTheTermuxAppFirst;

  /// No description provided for @runCommandPermission.
  ///
  /// In en, this message translates to:
  /// **'RUN_COMMAND permission'**
  String get runCommandPermission;

  /// No description provided for @runCommandPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Run command permission granted'**
  String get runCommandPermissionGranted;

  /// No description provided for @youMustGrantTheRunCommands.
  ///
  /// In en, this message translates to:
  /// **'You must grant the \"Run commands\" permission manually (App info → Permissions → More)'**
  String get youMustGrantTheRunCommands;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @externalAppsMayRunCommands.
  ///
  /// In en, this message translates to:
  /// **'External apps may run commands'**
  String get externalAppsMayRunCommands;

  /// No description provided for @permissionDetectedButTermuxRefusesTo.
  ///
  /// In en, this message translates to:
  /// **'Permission detected, but Termux refuses to run commands. Run the command, then tap \"Check again\"'**
  String get permissionDetectedButTermuxRefusesTo;

  /// No description provided for @grantTheRunCommandPermissionAbove.
  ///
  /// In en, this message translates to:
  /// **'Grant the RUN_COMMAND permission above first'**
  String get grantTheRunCommandPermissionAbove;

  /// No description provided for @copyAndOpenTermux.
  ///
  /// In en, this message translates to:
  /// **'Copy and open Termux'**
  String get copyAndOpenTermux;

  /// No description provided for @copiedOpeningTermux.
  ///
  /// In en, this message translates to:
  /// **'Copied! Opening Termux...'**
  String get copiedOpeningTermux;

  /// No description provided for @drawOverAppsPermission.
  ///
  /// In en, this message translates to:
  /// **'Draw over apps permission'**
  String get drawOverAppsPermission;

  /// No description provided for @overlayPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Overlay permission granted'**
  String get overlayPermissionGranted;

  /// No description provided for @android10NeedsThisPermissionTo.
  ///
  /// In en, this message translates to:
  /// **'Android 10+ needs this permission to start the foreground terminal automatically'**
  String get android10NeedsThisPermissionTo;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @termuxEnvironmentVariables.
  ///
  /// In en, this message translates to:
  /// **'Termux environment variables'**
  String get termuxEnvironmentVariables;

  /// No description provided for @prefixIsSetCorrectly.
  ///
  /// In en, this message translates to:
  /// **'PREFIX is set correctly'**
  String get prefixIsSetCorrectly;

  /// No description provided for @cannotAccessPrefixUsrBin.
  ///
  /// In en, this message translates to:
  /// **'Cannot access \$PREFIX/usr/bin'**
  String get cannotAccessPrefixUsrBin;

  /// No description provided for @fix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fix;

  /// No description provided for @sshServiceStatus.
  ///
  /// In en, this message translates to:
  /// **'SSH service status'**
  String get sshServiceStatus;

  /// No description provided for @sshdIsRunningPort8022.
  ///
  /// In en, this message translates to:
  /// **'sshd is running (port 8022)'**
  String get sshdIsRunningPort8022;

  /// No description provided for @sshdServiceNotDetected.
  ///
  /// In en, this message translates to:
  /// **'sshd service not detected'**
  String get sshdServiceNotDetected;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @batteryOptimization.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization ({oem})'**
  String batteryOptimization(Object oem);

  /// No description provided for @batteryOptimizationExemption.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization exemption'**
  String get batteryOptimizationExemption;

  /// No description provided for @deviceDetectedTurnOffTheBattery.
  ///
  /// In en, this message translates to:
  /// **'{oem} device detected. Turn off the battery restrictions manually to keep Termux from disconnecting'**
  String deviceDetectedTurnOffTheBattery(Object oem);

  /// No description provided for @exemptingTermuxFromBatteryOptimizationIs.
  ///
  /// In en, this message translates to:
  /// **'Exempting Termux from battery optimization is recommended so the system does not kill the service'**
  String get exemptingTermuxFromBatteryOptimizationIs;

  /// No description provided for @setupGuide.
  ///
  /// In en, this message translates to:
  /// **'{vendor} setup guide'**
  String setupGuide(Object vendor);

  /// No description provided for @followTheseStepsToKeepThe.
  ///
  /// In en, this message translates to:
  /// **'Follow these steps to keep the system from killing background apps:'**
  String get followTheseStepsToKeepThe;

  /// No description provided for @settingsPath.
  ///
  /// In en, this message translates to:
  /// **'Settings path: {settingsPath}'**
  String settingsPath(Object settingsPath);

  /// No description provided for @guideCopied.
  ///
  /// In en, this message translates to:
  /// **'Guide copied'**
  String get guideCopied;

  /// No description provided for @copyGuide.
  ///
  /// In en, this message translates to:
  /// **'Copy guide'**
  String get copyGuide;

  /// No description provided for @openBatterySettings.
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get openBatterySettings;

  /// No description provided for @cannotOpenTheBrowserTheGithub.
  ///
  /// In en, this message translates to:
  /// **'Cannot open the browser, the GitHub download link was copied'**
  String get cannotOpenTheBrowserTheGithub;

  /// No description provided for @termuxEnvironmentProblem.
  ///
  /// In en, this message translates to:
  /// **'Termux environment problem'**
  String get termuxEnvironmentProblem;

  /// No description provided for @cannotAccessPrefixUsrBin2.
  ///
  /// In en, this message translates to:
  /// **'Cannot access \$PREFIX/usr/bin.\n\n'**
  String get cannotAccessPrefixUsrBin2;

  /// No description provided for @thisMayBeBecauseTermuxIs.
  ///
  /// In en, this message translates to:
  /// **'This may be because Termux is not installed correctly, or storage permission is not granted.\n\n'**
  String get thisMayBeBecauseTermuxIs;

  /// No description provided for @tryReinstallingTermuxOrRunningTermux.
  ///
  /// In en, this message translates to:
  /// **'Try reinstalling Termux or running termux-setup-storage.'**
  String get tryReinstallingTermuxOrRunningTermux;

  /// No description provided for @fixCommandCopied.
  ///
  /// In en, this message translates to:
  /// **'Fix command copied'**
  String get fixCommandCopied;

  /// No description provided for @copyFixCommandTermuxSetupStorage.
  ///
  /// In en, this message translates to:
  /// **'Copy fix command (termux-setup-storage)'**
  String get copyFixCommandTermuxSetupStorage;

  /// No description provided for @tryingToStartTheSshService.
  ///
  /// In en, this message translates to:
  /// **'Trying to start the SSH service...'**
  String get tryingToStartTheSshService;

  /// No description provided for @environmentCheck.
  ///
  /// In en, this message translates to:
  /// **'Environment check'**
  String get environmentCheck;

  /// No description provided for @checkingTheTermuxEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Checking the Termux environment...'**
  String get checkingTheTermuxEnvironment;

  /// No description provided for @continueSetup.
  ///
  /// In en, this message translates to:
  /// **'Continue setup'**
  String get continueSetup;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @afterwardsComeBackHereAndTap.
  ///
  /// In en, this message translates to:
  /// **'Afterwards, come back here and tap \"Retry connection\"'**
  String get afterwardsComeBackHereAndTap;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @detectedSshUsername.
  ///
  /// In en, this message translates to:
  /// **'Detected SSH username'**
  String get detectedSshUsername;

  /// No description provided for @cannotDetectUsernameAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Cannot detect username automatically'**
  String get cannotDetectUsernameAutomatically;

  /// No description provided for @uid.
  ///
  /// In en, this message translates to:
  /// **'UID: {uid}'**
  String uid(Object uid);

  /// No description provided for @pleaseEnterItManually.
  ///
  /// In en, this message translates to:
  /// **'Please enter it manually'**
  String get pleaseEnterItManually;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @ifTheConnectionFailsRunWhoami.
  ///
  /// In en, this message translates to:
  /// **'💡 If the connection fails, run whoami in Termux to check the username'**
  String get ifTheConnectionFailsRunWhoami;

  /// No description provided for @setSshUsername.
  ///
  /// In en, this message translates to:
  /// **'Set SSH username'**
  String get setSshUsername;

  /// No description provided for @enterTheUsernameThatWhoamiShows.
  ///
  /// In en, this message translates to:
  /// **'Enter the username that whoami shows in Termux:'**
  String get enterTheUsernameThatWhoamiShows;

  /// No description provided for @usernameSaved.
  ///
  /// In en, this message translates to:
  /// **'Username saved: {username}'**
  String usernameSaved(Object username);

  /// No description provided for @settingUpPermissions.
  ///
  /// In en, this message translates to:
  /// **'Setting up permissions...'**
  String get settingUpPermissions;

  /// No description provided for @allowExternalApps.
  ///
  /// In en, this message translates to:
  /// **'Allow external apps'**
  String get allowExternalApps;

  /// No description provided for @soTheIdeCanRunCommands.
  ///
  /// In en, this message translates to:
  /// **'So the IDE can run commands in Termux,\nexternal app access must be enabled in Termux.'**
  String get soTheIdeCanRunCommands;

  /// No description provided for @runTheFollowingCommandInTermux.
  ///
  /// In en, this message translates to:
  /// **'Run the following command in Termux:'**
  String get runTheFollowingCommandInTermux;

  /// No description provided for @tipThisPermissionCanOnlyBe.
  ///
  /// In en, this message translates to:
  /// **'💡 Tip: this permission can only be set manually, not automatically.\nContinue with the next step afterwards.'**
  String get tipThisPermissionCanOnlyBe;

  /// No description provided for @testConnectionTapWhenDone.
  ///
  /// In en, this message translates to:
  /// **'Test connection (tap when done)'**
  String get testConnectionTapWhenDone;

  /// No description provided for @commandCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Command copied to clipboard'**
  String get commandCopiedToClipboard;

  /// No description provided for @copyCommandAndOpenTermux.
  ///
  /// In en, this message translates to:
  /// **'Copy command and open Termux'**
  String get copyCommandAndOpenTermux;

  /// No description provided for @iMDoneContinue.
  ///
  /// In en, this message translates to:
  /// **'I\'m done, continue'**
  String get iMDoneContinue;

  /// No description provided for @repairingEnvironmentAndInstallingDependencies.
  ///
  /// In en, this message translates to:
  /// **'Repairing environment and installing dependencies...'**
  String get repairingEnvironmentAndInstallingDependencies;

  /// No description provided for @dependencyCheck.
  ///
  /// In en, this message translates to:
  /// **'Dependency check'**
  String get dependencyCheck;

  /// No description provided for @toMakeSureTheIdeWorks.
  ///
  /// In en, this message translates to:
  /// **'To make sure the IDE works, the following components need to be checked and installed:\n\n• Git (version control)\n• Compilers (Clang, CMake, Ninja)\n• GUI libraries (GTK3)\n• System package update (pkg upgrade)'**
  String get toMakeSureTheIdeWorks;

  /// No description provided for @gitIsInstalledAndTheEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Git is installed and the environment is OK'**
  String get gitIsInstalledAndTheEnvironment;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get nextStep;

  /// No description provided for @gitIsMissingOrDependenciesAre.
  ///
  /// In en, this message translates to:
  /// **'Git is missing or dependencies are not met'**
  String get gitIsMissingOrDependenciesAre;

  /// No description provided for @fixEnvironmentWithOneTapRecommended.
  ///
  /// In en, this message translates to:
  /// **'Fix environment with one tap (recommended)'**
  String get fixEnvironmentWithOneTapRecommended;

  /// No description provided for @skipNotRecommended.
  ///
  /// In en, this message translates to:
  /// **'Skip (not recommended)'**
  String get skipNotRecommended;

  /// No description provided for @termuxNotDetected.
  ///
  /// In en, this message translates to:
  /// **'Termux not detected'**
  String get termuxNotDetected;

  /// No description provided for @thisAppNeedsTheTermuxEnvironment.
  ///
  /// In en, this message translates to:
  /// **'This app needs the Termux environment.\nPlease install Termux first (F-Droid version recommended).'**
  String get thisAppNeedsTheTermuxEnvironment;

  /// No description provided for @downloadFromFDroid.
  ///
  /// In en, this message translates to:
  /// **'Download from F-Droid'**
  String get downloadFromFDroid;

  /// No description provided for @iHaveInstalledItContinue.
  ///
  /// In en, this message translates to:
  /// **'I have installed it, continue'**
  String get iHaveInstalledItContinue;

  /// No description provided for @graphicalInterfaceX11Setup.
  ///
  /// In en, this message translates to:
  /// **'Graphical interface (X11) setup'**
  String get graphicalInterfaceX11Setup;

  /// No description provided for @toDisplayTheScreensOfFlutter.
  ///
  /// In en, this message translates to:
  /// **'To display the screens of Flutter apps,\nthe X11 display server must be installed.'**
  String get toDisplayTheScreensOfFlutter;

  /// No description provided for @n1RequiredPackages.
  ///
  /// In en, this message translates to:
  /// **'1. Required packages'**
  String get n1RequiredPackages;

  /// No description provided for @installX11WithOneTapAuto.
  ///
  /// In en, this message translates to:
  /// **'Install X11 with one tap (auto fix)'**
  String get installX11WithOneTapAuto;

  /// No description provided for @n2InstallTheTermuxX11App.
  ///
  /// In en, this message translates to:
  /// **'2. Install the Termux:X11 app'**
  String get n2InstallTheTermuxX11App;

  /// No description provided for @downloadAndInstallTheCompanionAndroid.
  ///
  /// In en, this message translates to:
  /// **'Download and install the companion Android app:'**
  String get downloadAndInstallTheCompanionAndroid;

  /// No description provided for @downloadFromGithub.
  ///
  /// In en, this message translates to:
  /// **'Download from GitHub'**
  String get downloadFromGithub;

  /// No description provided for @skipCommandLineOnly.
  ///
  /// In en, this message translates to:
  /// **'Skip (command line only)'**
  String get skipCommandLineOnly;

  /// No description provided for @iMDoneNext.
  ///
  /// In en, this message translates to:
  /// **'I\'m done, next'**
  String get iMDoneNext;

  /// No description provided for @welcomeToTermuxFlutterIde.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Termux Flutter IDE'**
  String get welcomeToTermuxFlutterIde;

  /// No description provided for @thisWizardHelpsYouSetUp.
  ///
  /// In en, this message translates to:
  /// **'This wizard helps you set up a Flutter development environment in Termux.\nWe will check the SSH connection and install the required tools.'**
  String get thisWizardHelpsYouSetUp;

  /// No description provided for @sshConnected2.
  ///
  /// In en, this message translates to:
  /// **'SSH connected'**
  String get sshConnected2;

  /// No description provided for @notConnectedToTermuxYet.
  ///
  /// In en, this message translates to:
  /// **'Not connected to Termux yet'**
  String get notConnectedToTermuxYet;

  /// No description provided for @n1RunTheCommandInTermux.
  ///
  /// In en, this message translates to:
  /// **'1. Run the command in Termux (Port: 8022)'**
  String get n1RunTheCommandInTermux;

  /// No description provided for @noteIfYouSetItUp.
  ///
  /// In en, this message translates to:
  /// **'Note: if you set it up manually, set the password to termux'**
  String get noteIfYouSetItUp;

  /// No description provided for @startAutomaticSetup.
  ///
  /// In en, this message translates to:
  /// **'Start automatic setup'**
  String get startAutomaticSetup;

  /// No description provided for @theIdeWillTryToSet.
  ///
  /// In en, this message translates to:
  /// **'The IDE will try to set up the Termux SSH environment in the background.'**
  String get theIdeWillTryToSet;

  /// No description provided for @watchTheNotificationBarAndAllow.
  ///
  /// In en, this message translates to:
  /// **'Watch the notification bar and allow any Termux permission requests.'**
  String get watchTheNotificationBarAndAllow;

  /// No description provided for @startSetup.
  ///
  /// In en, this message translates to:
  /// **'Start setup'**
  String get startSetup;

  /// No description provided for @connected2.
  ///
  /// In en, this message translates to:
  /// **'Connected!'**
  String get connected2;

  /// No description provided for @theSshEnvironmentIsSetUp.
  ///
  /// In en, this message translates to:
  /// **'The SSH environment is set up, you can continue.'**
  String get theSshEnvironmentIsSetUp;

  /// No description provided for @great.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get great;

  /// No description provided for @settingUp.
  ///
  /// In en, this message translates to:
  /// **'Setting up...'**
  String get settingUp;

  /// No description provided for @n2TryAutomaticSshSetup.
  ///
  /// In en, this message translates to:
  /// **'2. Try automatic SSH setup'**
  String get n2TryAutomaticSshSetup;

  /// No description provided for @havingTroublePermissionsAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Having trouble? (permissions and password)'**
  String get havingTroublePermissionsAndPassword;

  /// No description provided for @ifAutomaticSshSetupDoesNothing.
  ///
  /// In en, this message translates to:
  /// **'If \"Automatic SSH setup\" does nothing:'**
  String get ifAutomaticSshSetupDoesNothing;

  /// No description provided for @makeSureYouRanTheCommand.
  ///
  /// In en, this message translates to:
  /// **'Make sure you ran the command in the \"Permission setup\" step and enabled \"Allow external apps\", otherwise the IDE cannot control Termux.'**
  String get makeSureYouRanTheCommand;

  /// No description provided for @ifYouSeeADisplayOver.
  ///
  /// In en, this message translates to:
  /// **'If you see a \"Display over other apps\" error:'**
  String get ifYouSeeADisplayOver;

  /// No description provided for @grantOverlayPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant overlay permission'**
  String get grantOverlayPermission;

  /// No description provided for @manualSetupReminder.
  ///
  /// In en, this message translates to:
  /// **'Manual setup reminder:'**
  String get manualSetupReminder;

  /// No description provided for @ifAutomaticSetupFailsRunPasswd.
  ///
  /// In en, this message translates to:
  /// **'If automatic setup fails, run passwd in Termux and set the password to termux, then run sshd to start the service.'**
  String get ifAutomaticSetupFailsRunPasswd;

  /// No description provided for @flutterInstalled.
  ///
  /// In en, this message translates to:
  /// **'Flutter installed'**
  String get flutterInstalled;

  /// No description provided for @yourDevelopmentEnvironmentIsReady.
  ///
  /// In en, this message translates to:
  /// **'Your development environment is ready!'**
  String get yourDevelopmentEnvironmentIsReady;

  /// No description provided for @installingFlutter.
  ///
  /// In en, this message translates to:
  /// **'Installing Flutter...'**
  String get installingFlutter;

  /// No description provided for @installationMayTake1020Minutes.
  ///
  /// In en, this message translates to:
  /// **'Installation may take 10-20 minutes\nKeep a stable network connection and Termux in the foreground'**
  String get installationMayTake1020Minutes;

  /// No description provided for @iFinishedInstallingInTermuxCheck.
  ///
  /// In en, this message translates to:
  /// **'I finished installing in Termux, check now'**
  String get iFinishedInstallingInTermuxCheck;

  /// No description provided for @installFlutterSdk.
  ///
  /// In en, this message translates to:
  /// **'Install Flutter SDK'**
  String get installFlutterSdk;

  /// No description provided for @tapTheButtonBelowToInstall.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to install the Flutter development environment automatically\n(using the termux-flutter-wsl script)'**
  String get tapTheButtonBelowToInstall;

  /// No description provided for @installationStartedCheckTheTermuxApp.
  ///
  /// In en, this message translates to:
  /// **'Installation started, check the Termux app'**
  String get installationStartedCheckTheTermuxApp;

  /// No description provided for @installFlutterWithOneTap.
  ///
  /// In en, this message translates to:
  /// **'Install Flutter with one tap'**
  String get installFlutterWithOneTap;

  /// No description provided for @alreadyInstalledSkip.
  ///
  /// In en, this message translates to:
  /// **'Already installed (skip)'**
  String get alreadyInstalledSkip;

  /// No description provided for @advancedManualInstallation.
  ///
  /// In en, this message translates to:
  /// **'Advanced: manual installation'**
  String get advancedManualInstallation;

  /// No description provided for @runTheFollowingCommandsInTermux.
  ///
  /// In en, this message translates to:
  /// **'Run the following commands in Termux:'**
  String get runTheFollowingCommandsInTermux;

  /// No description provided for @setupComplete.
  ///
  /// In en, this message translates to:
  /// **'Setup complete!'**
  String get setupComplete;

  /// No description provided for @youCanNowStartDevelopingApps.
  ///
  /// In en, this message translates to:
  /// **'You can now start developing apps with Termux Flutter IDE.'**
  String get youCanNowStartDevelopingApps;

  /// No description provided for @iVeEnabledItNext.
  ///
  /// In en, this message translates to:
  /// **'I\'ve enabled it, next'**
  String get iVeEnabledItNext;

  /// No description provided for @next2.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next2;

  /// No description provided for @skipUseBridge.
  ///
  /// In en, this message translates to:
  /// **'Skip (use Bridge)'**
  String get skipUseBridge;

  /// No description provided for @startCoding.
  ///
  /// In en, this message translates to:
  /// **'Start coding'**
  String get startCoding;

  /// No description provided for @noConfigurations.
  ///
  /// In en, this message translates to:
  /// **'No Configurations'**
  String get noConfigurations;

  /// No description provided for @failedToOpenConfig.
  ///
  /// In en, this message translates to:
  /// **'Failed to open config: {error}'**
  String failedToOpenConfig(Object error);

  /// No description provided for @editConfigurations.
  ///
  /// In en, this message translates to:
  /// **'Edit Configurations'**
  String get editConfigurations;

  /// No description provided for @adbWirelessConnect.
  ///
  /// In en, this message translates to:
  /// **'ADB Wireless Connect'**
  String get adbWirelessConnect;

  /// No description provided for @enterIpPortEG192.
  ///
  /// In en, this message translates to:
  /// **'Enter IP:Port (e.g. 192.168.1.5:5555)'**
  String get enterIpPortEG192;

  /// No description provided for @ipPort.
  ///
  /// In en, this message translates to:
  /// **'IP:Port'**
  String get ipPort;

  /// No description provided for @adbConnect.
  ///
  /// In en, this message translates to:
  /// **'ADB Connect'**
  String get adbConnect;

  /// No description provided for @hotReloadR.
  ///
  /// In en, this message translates to:
  /// **'Hot Reload (r)'**
  String get hotReloadR;

  /// No description provided for @hotRestartR.
  ///
  /// In en, this message translates to:
  /// **'Hot Restart (R)'**
  String get hotRestartR;

  /// No description provided for @debugConsole.
  ///
  /// In en, this message translates to:
  /// **'Debug Console'**
  String get debugConsole;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @clearConsole.
  ///
  /// In en, this message translates to:
  /// **'Clear Console'**
  String get clearConsole;

  /// No description provided for @pleaseOpenAFlutterProjectFirst.
  ///
  /// In en, this message translates to:
  /// **'Please open a Flutter project first'**
  String get pleaseOpenAFlutterProjectFirst;

  /// No description provided for @bridgeConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Bridge connection failed'**
  String get bridgeConnectionFailed;

  /// No description provided for @bridgeConnectionFailed2.
  ///
  /// In en, this message translates to:
  /// **'Bridge connection failed: {error}'**
  String bridgeConnectionFailed2(Object error);

  /// No description provided for @thisFolderIsNotAValid.
  ///
  /// In en, this message translates to:
  /// **'This folder is not a valid Flutter project'**
  String get thisFolderIsNotAValid;

  /// No description provided for @pleaseInstallTheTermuxX11App.
  ///
  /// In en, this message translates to:
  /// **'Please install the Termux:X11 app first (see the setup wizard)'**
  String get pleaseInstallTheTermuxX11App;

  /// No description provided for @runError.
  ///
  /// In en, this message translates to:
  /// **'Run error: {error}'**
  String runError(Object error);

  /// No description provided for @flutterBuildApkFailed.
  ///
  /// In en, this message translates to:
  /// **'flutter build apk failed'**
  String get flutterBuildApkFailed;

  /// No description provided for @termuxX11Required.
  ///
  /// In en, this message translates to:
  /// **'Termux:X11 required'**
  String get termuxX11Required;

  /// No description provided for @termuxCannotShowGraphicalInterfacesBy.
  ///
  /// In en, this message translates to:
  /// **'Termux cannot show graphical interfaces by itself; Termux:X11 is needed to display windows on Android.'**
  String get termuxCannotShowGraphicalInterfacesBy;

  /// No description provided for @termuxX11IsNotInstalledOn.
  ///
  /// In en, this message translates to:
  /// **'Termux:X11 is not installed on your device.'**
  String get termuxX11IsNotInstalledOn;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @installedRetry.
  ///
  /// In en, this message translates to:
  /// **'Installed (retry)'**
  String get installedRetry;

  /// No description provided for @hotReload.
  ///
  /// In en, this message translates to:
  /// **'Hot Reload'**
  String get hotReload;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @stopQ.
  ///
  /// In en, this message translates to:
  /// **'Stop (q)'**
  String get stopQ;

  /// No description provided for @connecting2.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting2;

  /// No description provided for @running3.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running3;

  /// No description provided for @stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get stopped;

  /// No description provided for @error3.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error3;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @oemPathXiaomiApps.
  ///
  /// In en, this message translates to:
  /// **'Settings → App settings → Manage apps → Termux'**
  String get oemPathXiaomiApps;

  /// No description provided for @oemPathHuaweiAppLaunch.
  ///
  /// In en, this message translates to:
  /// **'Settings → Apps → App launch'**
  String get oemPathHuaweiAppLaunch;

  /// No description provided for @oemPathOppoBattery.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → More battery settings'**
  String get oemPathOppoBattery;

  /// No description provided for @oemPathSamsungBattery.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery and device care → Battery'**
  String get oemPathSamsungBattery;

  /// No description provided for @oemPathVivoHighPower.
  ///
  /// In en, this message translates to:
  /// **'Settings → More settings → Apps → High power consumption'**
  String get oemPathVivoHighPower;

  /// No description provided for @oemPathAsusPowerMaster.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → PowerMaster'**
  String get oemPathAsusPowerMaster;

  /// No description provided for @oemPathAppsTermuxBattery.
  ///
  /// In en, this message translates to:
  /// **'Settings → Apps → Termux → Battery'**
  String get oemPathAppsTermuxBattery;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
