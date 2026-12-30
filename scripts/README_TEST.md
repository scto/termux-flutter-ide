# UI test script guide

## Overview

`test_ide_ui.sh` is an automated UI test script that tests the Termux Flutter IDE functionally via ADB commands.

## Prerequisites

1. **ADB installed and configured**
   ```bash
   # Check whether ADB is available
   which adb
   ```

2. **Device connected**
   ```bash
   # List connected devices
   adb devices
   ```

3. **Flutter environment (using fvm)**
   ```bash
   # Check that fvm works
   fvm flutter --version
   ```

4. **Termux installed on the test device**

## Quick start

### Run the full test

```bash
cd <repo>
./scripts/test_ide_ui.sh
```

### Choose a device ID

```bash
DEVICE_ID=YOUR_DEVICE_ID ./scripts/test_ide_ui.sh
```

## Test flow

The script runs these steps automatically:

### 1. Setup phase
- ✓ Check the device connection
- ✓ Set the Termux SSH password
- ✓ Grant the RUN_COMMAND permission
- ✓ Build and install the APK
- ✓ Create a test project

### 2. Testing phase
- ✓ Test IDE start-up
- ✓ Test the navigation drawer
- ✓ Test the Explorer tab
- ✓ Test the Terminal tab
- ✓ Test the Search tab
- ✓ Test Open Folder

### 3. Cleanup phase
- ✓ Close the IDE app
- ✓ Generate the test report

## Output files

### Screenshot directory
```
/tmp/ide_test_screenshots/
├── 01_ide_launched.png
├── 02_drawer_opened.png
├── 03_explorer_tab.png
├── 04_terminal_tab.png
├── 05_search_tab.png
├── 06_open_folder.png
└── test_report.md
```

### Log file
```
/tmp/ide_ui_test.log
```

## Configuration

Customize the configuration with environment variables:

```bash
# Device ID (default: RFCNC0WNT9H)
export DEVICE_ID="YOUR_DEVICE_ID"

# Screenshot directory (default: /tmp/ide_test_screenshots)
export SCREENSHOT_DIR="/custom/path/screenshots"

# Log file path (default: /tmp/ide_ui_test.log)
export LOG_FILE="/custom/path/test.log"
```

## Test functions

### Core functions

#### `check_device()`
Checks the ADB device connection

#### `setup_ssh_password()`
Sets the SSH password in Termux to "termux"

#### `grant_permissions()`
Grants the IDE app the Termux RUN_COMMAND permission

#### `install_apk()`
Builds the debug APK and installs it on the device

#### `launch_ide()`
Starts the IDE app

#### `test_ide_launch()`
Verifies that the IDE started

#### `test_drawer_menu()`
Tests the side navigation drawer

#### `test_explorer_tab()`
Tests the Explorer tab

#### `test_terminal_tab()`
Tests the Terminal tab

#### `test_search_tab()`
Tests the Search tab

#### `test_open_folder()`
Tests Open Folder

#### `create_test_project()`
Creates a test project structure in Termux

### Helper functions

#### `log(message)`
Writes a message to the log file

#### `success(message)`
Shows a success message (green)

#### `fail(message)`
Shows a failure message (red)

#### `info(message)`
Shows an info message (yellow)

#### `take_screenshot(name)`
Captures and saves a screenshot

#### `tap(x, y, description)`
Simulates a tap

## Coordinate reference

The test script uses these screen coordinates (based on a 1080x2400 resolution):

```
UI Element          X      Y
────────────────────────────
Hamburger Menu     50    100
Folder Icon       476    119
Explorer Tab      117   1481
Terminal Tab      352   1481
Search Tab        588   1481
Open Folder       280    967
New Project       237   1013
Settings          160   1379
```

## Troubleshooting

### Problem: device not connected
```bash
# Check that USB debugging is enabled
adb devices

# Reconnect the device
adb kill-server
adb start-server
```

### Problem: permission denied
```bash
# Grant the permission manually
adb shell pm grant com.iml1s.termux_flutter_ide com.termux.permission.RUN_COMMAND
```

### Problem: APK build fails
```bash
# Clean and rebuild
fvm flutter clean
fvm flutter pub get
fvm flutter build apk --debug
```

### Problem: Termux SSH setup fails
```bash
# Set the password manually in Termux
adb shell
run-as com.termux
passwd
# Enter: termux
```

## Extending the tests

### Add a new test function

```bash
test_my_feature() {
    info "Testing my feature..."

    # Perform the action
    tap 100 200 "My button"
    sleep 1

    # Capture the result
    take_screenshot "my_feature"

    # Verify
    if [ some_condition ]; then
        success "My feature works"
    else
        fail "My feature failed"
    fi
}
```

### Call it from main()

```bash
main() {
    # ... existing tests ...
    test_my_feature
    # ...
}
```

## Continuous integration

### Use in CI/CD

```yaml
# .github/workflows/ui-test.yml
name: UI Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Setup Android SDK
        uses: android-actions/setup-android@v2
      - name: Run UI Tests
        run: ./scripts/test_ide_ui.sh
```

## Related documents

- [Sample test report](../docs/ide-ui-test-report-2026-01-07.md)
- [IDE README](../README.md)
- [Official ADB documentation](https://developer.android.com/studio/command-line/adb)

## Contributing

Improvements to the test script are welcome! Please follow these guidelines:

1. Keep functions small with a single responsibility
2. Add proper error handling
3. Log every action
4. Add screenshots for new features
5. Update this README

## License

Same license as the main project.
