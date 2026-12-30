# Termux Flutter IDE - UI test report

**Test date:** 2026-01-07
**Test device:** Samsung SM-G9960 (RFCNC0WNT9H)
**IDE version:** Debug build
**Test method:** ADB UI automation

## Summary

This test exercised the Termux Flutter IDE user interface functionally via the ADB command line. It covered IDE
start-up, permission grants, navigation and the accessibility of the main feature modules.

## Test environment setup

### 1. Termux SSH configuration
```bash
# Set the SSH password to "termux"
adb shell "run-as com.termux sh -c 'echo -e \"termux\ntermux\" | passwd'"
```
**Result:** ✅ Success

### 2. Permission grant
```bash
# Grant the RUN_COMMAND permission
adb shell "pm grant com.iml1s.termux_flutter_ide com.termux.permission.RUN_COMMAND"
```
**Result:** ✅ Success

### 3. APK installation
```bash
# Build and install the debug APK
fvm flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```
**Result:** ✅ Success

### 4. Test data preparation
Created a test project structure in Termux:
```
~/test_projects/
├── hello.dart
├── README.md
├── lib/
│   └── calculator.dart
├── src/
└── docs/
```
**Result:** ✅ Success

## Test results

### ✅ Passed tests

#### 1. IDE start-up
- **Test:** start the IDE with the monkey tool
- **Command:** `adb shell monkey -p com.iml1s.termux_flutter_ide -c android.intent.category.LAUNCHER 1`
- **Result:** the IDE started and showed the main screen
- **Screenshot:** 01_ide_launched.png

#### 2. Side menu
- **Test:** open the navigation drawer and check the menu items
- **Action:** tap the hamburger menu icon (50, 100)
- **Result:** the side menu opened
- **Items shown:**
  - Explorer
  - Search
  - Source Control
  - Run and Debug
  - Open Folder
  - Clone from GitHub
  - New Flutter Project
  - Run Project
  - Command Palette
  - Settings
- **Screenshot:** 02_drawer_opened.png

#### 3. Explorer tab
- **Test:** tap the Explorer tab in the bottom navigation
- **Action:** tap coordinates (117, 1481)
- **Result:** the tab is tappable and switches to the Explorer view
- **Shown:** "No Project Selected" state
- **Screenshot:** 03_explorer_tab.png

#### 4. Terminal tab
- **Test:** tap the Terminal tab in the bottom navigation
- **Action:** tap coordinates (352, 1481)
- **Result:** the tab is tappable, but no terminal content is shown
- **Note:** a project must be opened before the terminal can be used
- **Screenshot:** 04_terminal_tab.png

#### 5. Search tab
- **Test:** tap the Search tab in the bottom navigation
- **Action:** tap coordinates (588, 1481)
- **Result:** the tab is accessible
- **Screenshot:** 05_search_tab.png

### ⚠️ Features that need more work

#### 1. Open Folder
- **Test:** tap "Open Folder" in the side menu
- **Action:** tap coordinates (280, 967)
- **Expected:** the system folder picker opens
- **Actual:** nothing happens, no folder picker is shown
- **Status:** ⚠️ not implemented yet
- **Suggestion:** implement an Android DocumentsProvider or a custom folder browser

#### 2. New Flutter Project
- **Test:** tap "New Flutter Project" in the side menu
- **Action:** tap coordinates (237, 1013)
- **Expected:** the new project dialog opens
- **Actual:** the debug panel opened instead of the project creation screen
- **Status:** ⚠️ broken
- **Suggestion:** check the routing logic so it navigates to the project creation flow

#### 3. Clone from GitHub
- **Test:** tap "Clone from GitHub" in the side menu
- **Action:** a dialog opens after tapping
- **Expected:** enter a URL and clone the repository
- **Actual:** the dialog is shown correctly, but cannot be closed by tapping outside or pressing back
- **Status:** ⚠️ UI behaviour problem
- **Suggestion:** fix the dialog's dismiss logic

#### 4. Terminal content
- **Test:** look at the contents of the Terminal tab
- **Actual:** the terminal area is empty, no prompt or output
- **Status:** ⚠️ needs a project context
- **Suggestion:** show a default shell or a hint when no project is open

#### 5. File browsing in Explorer
- **Test:** browse files in Explorer
- **Actual:** shows "No Project Selected"
- **Status:** ⚠️ a project must be opened
- **Suggestion:** offer a "browse file system" option even without an open project

## Issues found

### 1. Dialog cannot be closed
- **Description:** the "Clone from GitHub" dialog cannot be closed the usual way
- **Impact:** hurts the user experience, the app has to be force-closed
- **Priority:** high
- **Suggested fix:**
  - handle the back key with `WillPopScope`
  - allow closing by tapping outside the dialog
  - make sure the Cancel button works

### 2. Features depend on a project context
- **Description:** most features (Terminal, File Explorer) need an open project first
- **Impact:** poor first-run experience
- **Priority:** medium
- **Suggested improvements:**
  - show a guide message when no project is open
  - provide a quick start tutorial
  - allow basic file browsing without a project

### 3. Open Folder not implemented
- **Description:** folder selection is not finished
- **Impact:** existing projects cannot be opened
- **Priority:** high
- **Implementation suggestion:**
  ```dart
  // Option 1: Android Storage Access Framework
  final result = await FilePicker.platform.getDirectoryPath();

  // Option 2: Custom file browser using SSH
  final files = await sshService.listDirectory('/data/data/com.termux/files/home');
  ```

## Performance observations

- **Start-up time:** ~3 seconds (from the monkey command to the screen)
- **Navigation response:** smooth, latency < 1 second
- **Memory usage:** not measured
- **CPU usage:** not measured

## Test script

An automated test script was created: `scripts/test_ide_ui.sh`

### Usage

```bash
# Run the full test suite
cd <repo>
./scripts/test_ide_ui.sh

# Choose a device
DEVICE_ID=RFCNC0WNT9H ./scripts/test_ide_ui.sh
```

### Script features
- ✅ Device connection check
- ✅ SSH password setup
- ✅ Permission grant
- ✅ APK build and installation
- ✅ Test project creation
- ✅ UI feature tests
- ✅ Automatic screenshots
- ✅ Test report generation

## Recommendations and next steps

### High priority
1. **Implement Open Folder** - a core feature, users must be able to open projects
2. **Fix the dialog dismiss problem** - hurts the user experience
3. **Fix the New Flutter Project routing** - make sure it navigates correctly

### Medium priority
4. **Improve the UX without a project** - provide guidance and basic features
5. **Show the terminal by default** - show a shell even without a project
6. **Add error handling** - show friendly messages for failed actions

### Low priority
7. **Performance optimization** - measure and optimize start-up and navigation
8. **Add integration tests** - complement the UI tests with Flutter integration_test
9. **User documentation** - write a user guide and tutorials

## Appendix

### Test coordinate reference
```
Hamburger Menu:  (50, 100)
Folder Icon:     (476, 119)
Explorer Tab:    (117, 1481)
Terminal Tab:    (352, 1481)
Search Tab:      (588, 1481)
Open Folder:     (280, 967)
New Project:     (237, 1013)
Settings:        (160, 1379)
```

### Related files
- Test script: `scripts/test_ide_ui.sh`
- Screenshots: `/tmp/ide_test_screenshots/`
- Test log: `/tmp/ide_ui_test.log`

### Test environment
```
Device: Samsung SM-G9960
OS: Android (version not specified)
ADB Version: Platform Tools
Flutter Version: (using fvm)
```

---

**Run by:** Claude Code
**Report generated:** 2026-01-07 01:13 UTC
