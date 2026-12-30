import 'dart:io';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// Android device compatibility service
///
/// Detects and solves Android and OEM-specific problems
class AndroidCompatibilityService {
  /// Android version
  static int get androidVersion {
    // Platform.version does not give the Android SDK version
    // We get it via a MethodChannel or use a default
    return 12; // Assume Android 12+ by default
  }

  /// Detects the OEM vendor
  static OemVendor detectOemVendor() {
    final brand = _getBrand().toLowerCase();
    final manufacturer = _getManufacturer().toLowerCase();
    final vendor = '$brand $manufacturer';

    if (vendor.contains('xiaomi') ||
        vendor.contains('redmi') ||
        vendor.contains('poco')) {
      return OemVendor.xiaomi;
    } else if (vendor.contains('huawei') || vendor.contains('honor')) {
      return OemVendor.huawei;
    } else if (vendor.contains('oppo') ||
        vendor.contains('realme') ||
        vendor.contains('oneplus')) {
      return OemVendor.oppo;
    } else if (vendor.contains('samsung')) {
      return OemVendor.samsung;
    } else if (vendor.contains('vivo')) {
      return OemVendor.vivo;
    } else if (vendor.contains('asus')) {
      return OemVendor.asus;
    } else if (vendor.contains('google') || vendor.contains('pixel')) {
      return OemVendor.google;
    }

    return OemVendor.other;
  }

  static String _getBrand() {
    // On a real Android device this comes from a MethodChannel
    // This is the fallback
    try {
      return Platform.environment['BRAND'] ?? 'unknown';
    } catch (_) {
      return 'unknown';
    }
  }

  static String _getManufacturer() {
    try {
      return Platform.environment['MANUFACTURER'] ?? 'unknown';
    } catch (_) {
      return 'unknown';
    }
  }

  /// Returns the vendor-specific battery saver guide
  static OemGuidance getOemGuidance(OemVendor vendor) {
    switch (vendor) {
      case OemVendor.xiaomi:
        return OemGuidance(
          vendorName: l10n.xiaomiRedmiPoco,
          hasAggressiveBatteryManagement: true,
          steps: [
            l10n.oemPathXiaomiApps,
            l10n.turnOffBatterySaverChooseNo,
            l10n.enableAutostart,
            l10n.lockTermuxInTheRecentApps,
          ],
          settingsPath: l10n.settingsBatteryPerformanceScenarioSettings,
          dontkillmyappUrl: 'https://dontkillmyapp.com/xiaomi',
        );
      case OemVendor.huawei:
        return OemGuidance(
          vendorName: l10n.huaweiHonor,
          hasAggressiveBatteryManagement: true,
          steps: [
            l10n.oemPathHuaweiAppLaunch,
            l10n.findTermuxSwitchToManageManually,
            l10n.enableAllThreeOptionsAutoLaunch,
            l10n.settingsBatteryAppLaunchAllowTermux,
          ],
          settingsPath: l10n.settingsBatteryAppLaunch,
          dontkillmyappUrl: 'https://dontkillmyapp.com/huawei',
        );
      case OemVendor.oppo:
        return OemGuidance(
          vendorName: 'OPPO/realme/OnePlus',
          hasAggressiveBatteryManagement: true,
          steps: [
            l10n.oemPathOppoBattery,
            l10n.turnOffOptimizeBatteryUsageFor,
            l10n.settingsAppsTermuxBattery,
            l10n.chooseAllowBackgroundActivity,
          ],
          settingsPath: l10n.settingsBattery,
          dontkillmyappUrl: 'https://dontkillmyapp.com/oppo',
        );
      case OemVendor.samsung:
        return OemGuidance(
          vendorName: l10n.samsung,
          hasAggressiveBatteryManagement: true,
          steps: [
            l10n.oemPathSamsungBattery,
            l10n.backgroundUsageLimitsNeverSleepingApps,
            l10n.addTermux,
            l10n.optionalTurnOffAutoOptimization,
          ],
          settingsPath: l10n.settingsBattery,
          dontkillmyappUrl: 'https://dontkillmyapp.com/samsung',
        );
      case OemVendor.vivo:
        return OemGuidance(
          vendorName: 'Vivo',
          hasAggressiveBatteryManagement: true,
          steps: [
            l10n.oemPathVivoHighPower,
            l10n.setTermuxToAllow,
            l10n.settingsBatteryHighPowerConsumption,
          ],
          settingsPath: l10n.settingsBattery,
          dontkillmyappUrl: 'https://dontkillmyapp.com/vivo',
        );
      case OemVendor.asus:
        return OemGuidance(
          vendorName: 'ASUS',
          hasAggressiveBatteryManagement: true,
          steps: [
            l10n.oemPathAsusPowerMaster,
            l10n.autostartManagerEnableTermux,
          ],
          settingsPath: l10n.settingsBattery,
          dontkillmyappUrl: 'https://dontkillmyapp.com/asus',
        );
      case OemVendor.google:
        return OemGuidance(
          vendorName: 'Google Pixel',
          hasAggressiveBatteryManagement: false,
          steps: [
            l10n.oemPathAppsTermuxBattery,
            l10n.chooseUnrestricted,
          ],
          settingsPath: l10n.settingsBattery,
          dontkillmyappUrl: 'https://dontkillmyapp.com/google',
        );
      case OemVendor.other:
        return OemGuidance(
          vendorName: l10n.other,
          hasAggressiveBatteryManagement: false,
          steps: [
            l10n.oemPathAppsTermuxBattery,
            l10n.chooseUnrestrictedOrDonTOptimize,
          ],
          settingsPath: l10n.settingsBattery,
          dontkillmyappUrl: 'https://dontkillmyapp.com',
        );
    }
  }

  /// Detects whether a problem is caused by the Phantom Process Killer
  static bool isPhantomProcessKillerIssue(String errorMessage) {
    // Signal 9 (SIGKILL) is usually a sign of the Phantom Process Killer
    final patterns = [
      'signal 9',
      'SIGKILL',
      'Process completed (signal 9)',
      'Killed',
    ];

    final lowerError = errorMessage.toLowerCase();
    return patterns.any((p) => lowerError.contains(p.toLowerCase()));
  }

  /// Returns the Phantom Process Killer fix guide
  static String getPhantomProcessKillerFix() {
    return l10n.theAndroid12PhantomProcessKiller;
  }
}

/// OEM vendor enum
enum OemVendor {
  xiaomi,
  huawei,
  oppo,
  samsung,
  vivo,
  asus,
  google,
  other,
}

/// OEM guidance data class
class OemGuidance {
  final String vendorName;
  final bool hasAggressiveBatteryManagement;
  final List<String> steps;
  final String settingsPath;
  final String dontkillmyappUrl;

  const OemGuidance({
    required this.vendorName,
    required this.hasAggressiveBatteryManagement,
    required this.steps,
    required this.settingsPath,
    required this.dontkillmyappUrl,
  });
}
