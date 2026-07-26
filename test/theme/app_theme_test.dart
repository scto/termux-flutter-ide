import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:termux_flutter_ide/theme/app_theme.dart';
import 'package:termux_flutter_ide/settings/settings_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppThemeMode Enum & ThemeData', () {
    test('enum has correct display names and ids', () {
      expect(
          AppThemeMode.catppuccinMocha.displayName, 'Catppuccin Mocha');
      expect(AppThemeMode.catppuccinMocha.id, 'catppuccin_mocha');

      expect(AppThemeMode.lightLatte.displayName,
          'Light (Catppuccin Latte)');
      expect(AppThemeMode.lightLatte.id, 'light_latte');

      expect(
          AppThemeMode.highContrast.displayName, 'High Contrast Dark');
      expect(AppThemeMode.highContrast.id, 'high_contrast');
    });

    test('getThemeData returns correct ThemeData per mode', () {
      final mocha = AppTheme.getThemeData(AppThemeMode.catppuccinMocha);
      expect(mocha.brightness, Brightness.dark);
      expect(mocha.scaffoldBackgroundColor, const Color(0xFF1E1E2E));

      final latte = AppTheme.getThemeData(AppThemeMode.lightLatte);
      expect(latte.brightness, Brightness.light);
      expect(latte.scaffoldBackgroundColor, const Color(0xFFEFF1F5));

      final contrast = AppTheme.getThemeData(AppThemeMode.highContrast);
      expect(contrast.brightness, Brightness.dark);
      expect(contrast.scaffoldBackgroundColor, Colors.black);
    });

    test('darkTheme getter matches catppuccinMocha', () {
      final defaultDark = AppTheme.darkTheme;
      final mocha = AppTheme.getThemeData(AppThemeMode.catppuccinMocha);
      expect(
          defaultDark.scaffoldBackgroundColor, mocha.scaffoldBackgroundColor);
    });
  });

  group('AppThemeNotifier Persistence', () {
    test('initial state defaults to catppuccinMocha', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final mode = container.read(appThemeProvider);
      expect(mode, AppThemeMode.catppuccinMocha);
    });

    test('setTheme updates state and saves to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(appThemeProvider.notifier);
      await notifier.setTheme(AppThemeMode.lightLatte);

      expect(container.read(appThemeProvider), AppThemeMode.lightLatte);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(kAppThemeKey), 'light_latte');
    });

    test('loads saved theme mode from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        kAppThemeKey: 'high_contrast',
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(appThemeProvider.notifier).loadFromPrefs();

      final mode = container.read(appThemeProvider);
      expect(mode, AppThemeMode.highContrast);
    });
  });
}
