# Termux Flutter environment setup session log

**Date**: 2026-01-05  
**Goal**: reinstall the Termux environment and configure the termux-flutter-wsl SDK

---

## Summary

The goal of this session was to rebuild the Termux environment from scratch for Flutter development. Main work:

1. **Remove the old environment and reinstall Termux**
2. **Install the termux-flutter-wsl SDK**
3. **Verify the environment configuration**

---

## Completed steps

### Phase 1: Clean Termux setup ✅

- Uninstalled the existing Termux app
- Downloaded and installed Termux v0.118.3 from GitHub Releases
- Started Termux and completed the initial setup
- Enabled `allow-external-apps=true` in `~/.termux/termux.properties`

### Phase 2: Install termux-flutter-wsl ✅

Ran the complete install script:

```bash
curl -sSL https://gitlab.com/aa22396584/termux-flutter-wsl/-/raw/master/install_flutter_complete.sh | bash
```

The script did the following:
- Flutter SDK installation (via a `.deb` package)
- Android SDK installation
- ARM64 NDK configuration
- Environment variables (`ANDROID_HOME`, `PATH`)
- Test APK build for verification

**Installation time**: about 15-20 minutes (on ARM64 hardware)

---

## IDE code changes

To make sure the IDE uses the `termux-flutter-wsl` SDK only, the following changes were made:

### 1. `lib/termux/termux_paths.dart`
- Set `flutterHome` to `~/.termux_ide/flutter`
- Removed the `/usr/opt/flutter` fallback

### 2. `lib/run/launch_config.dart`
- Removed the automatic detection of a system Flutter
- Hard-coded `userFlutterPath` to `~/.termux_ide/flutter/bin/flutter`
- Renamed the configuration to 'Flutter (Termux-WSL)'

### 3. `lib/termux/termux_bridge.dart`
- The `PATH` injection in `executeCommand` now prefers `~/.termux_ide/flutter/bin`
- `isFlutterInstalled` now checks `~/.termux_ide/flutter/bin/flutter`
- `executeCommandStream` also injects the PATH

---

## Remaining steps

### Phase 3: Configure X11

- [ ] Install the Termux:X11 APK manually
- [ ] Run `pkg install termux-x11-nightly` in Termux
- [ ] Set the `DISPLAY=:0` environment variable
- [ ] Start the termux-x11 server
- [ ] Start the Termux:X11 app

### Phase 4: Verify builds

- [ ] Create a test Flutter project: `flutter create test_app`
- [ ] Verify the Linux build: `flutter build linux`
- [ ] Verify the APK build: `flutter build apk --release`
- [ ] Record the results

---

## Important paths

| Item | Path |
|------|------|
| Flutter SDK | `/data/data/com.termux/files/usr/opt/flutter` |
| Flutter symlink (used by the IDE) | `~/.termux_ide/flutter` |
| Android SDK | `$HOME/android-sdk` |
| NDK | `$HOME/android-sdk/ndk/27.0.12077973` |

---

## Verification commands

```bash
# Check the Flutter path
which flutter
readlink -f $(which flutter)

# Check the symlink
ls -ld ~/.termux_ide/flutter

# Verify the environment
flutter doctor

# Verify the Android SDK
echo $ANDROID_HOME
```

---

## Notes

1. **Terminal input**: automated input sometimes piles up; press Enter or Ctrl+C manually to clear it
2. **Build time**: the first Gradle build on ARM64 hardware takes longer (5-10 minutes)
3. **X11 requirement**: Linux desktop apps need an X11 display server to run
