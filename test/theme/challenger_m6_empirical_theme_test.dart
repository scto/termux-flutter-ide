import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:termux_flutter_ide/theme/app_theme.dart';
import 'package:termux_flutter_ide/settings/settings_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Empirical Challenge 1: AppThemeMode Enum & ThemeData Properties', () {
    test('AppThemeMode enum has full coverage for all 3 themes', () {
      expect(AppThemeMode.values.length, 3);

      expect(AppThemeMode.catppuccinMocha.displayName, 'Catppuccin Mocha');
      expect(AppThemeMode.catppuccinMocha.id, 'catppuccin_mocha');

      expect(AppThemeMode.lightLatte.displayName, 'Light (Catppuccin Latte)');
      expect(AppThemeMode.lightLatte.id, 'light_latte');

      expect(AppThemeMode.highContrast.displayName, 'High Contrast Dark');
      expect(AppThemeMode.highContrast.id, 'high_contrast');
    });

    test('ThemeData properties for Catppuccin Mocha theme', () {
      final mocha = AppTheme.getThemeData(AppThemeMode.catppuccinMocha);

      expect(mocha.useMaterial3, isTrue);
      expect(mocha.brightness, Brightness.dark);
      expect(mocha.scaffoldBackgroundColor, const Color(0xFF1E1E2E));

      // ColorScheme
      expect(mocha.colorScheme.brightness, Brightness.dark);
      expect(mocha.colorScheme.surface, const Color(0xFF181825));
      expect(mocha.colorScheme.surfaceContainer, const Color(0xFF313244));

      // AppBarTheme
      expect(mocha.appBarTheme.backgroundColor, const Color(0xFF181825));
      expect(mocha.appBarTheme.elevation, 0);
      expect(mocha.appBarTheme.iconTheme?.color, Colors.white);
      expect(mocha.appBarTheme.titleTextStyle?.color, Colors.white);
      expect(mocha.appBarTheme.titleTextStyle?.fontSize, 16);
      expect(mocha.appBarTheme.titleTextStyle?.fontWeight, FontWeight.w600);

      // CardTheme
      expect(mocha.cardTheme.color, const Color(0xFF181825));

      // DividerTheme
      expect(mocha.dividerTheme.color, const Color(0xFF313244));
      expect(mocha.dividerTheme.thickness, 1);

      // Typography
      expect(mocha.textTheme.bodyMedium?.fontFamily, 'JetBrains Mono');
    });

    test('ThemeData properties for Light Latte theme', () {
      final latte = AppTheme.getThemeData(AppThemeMode.lightLatte);

      expect(latte.useMaterial3, isTrue);
      expect(latte.brightness, Brightness.light);
      expect(latte.scaffoldBackgroundColor, const Color(0xFFEFF1F5));

      // ColorScheme
      expect(latte.colorScheme.brightness, Brightness.light);
      expect(latte.colorScheme.surface, const Color(0xFFE6E9EF));
      expect(latte.colorScheme.surfaceContainer, const Color(0xFFCCD0DA));

      // AppBarTheme
      expect(latte.appBarTheme.backgroundColor, const Color(0xFFE6E9EF));
      expect(latte.appBarTheme.elevation, 0);
      expect(latte.appBarTheme.iconTheme?.color, const Color(0xFF4C4F69));
      expect(latte.appBarTheme.titleTextStyle?.color, const Color(0xFF4C4F69));
      expect(latte.appBarTheme.titleTextStyle?.fontSize, 16);
      expect(latte.appBarTheme.titleTextStyle?.fontWeight, FontWeight.w600);

      // CardTheme
      expect(latte.cardTheme.color, const Color(0xFFE6E9EF));

      // DividerTheme
      expect(latte.dividerTheme.color, const Color(0xFFCCD0DA));
      expect(latte.dividerTheme.thickness, 1);

      // Typography
      expect(latte.textTheme.bodyMedium?.fontFamily, 'JetBrains Mono');
    });

    test('ThemeData properties for High Contrast Dark theme', () {
      final contrast = AppTheme.getThemeData(AppThemeMode.highContrast);

      expect(contrast.useMaterial3, isTrue);
      expect(contrast.brightness, Brightness.dark);
      expect(contrast.scaffoldBackgroundColor, Colors.black);

      // ColorScheme
      expect(contrast.colorScheme.brightness, Brightness.dark);
      expect(contrast.colorScheme.surface, const Color(0xFF121212));
      expect(contrast.colorScheme.surfaceContainer, const Color(0xFF1E1E1E));

      // AppBarTheme
      expect(contrast.appBarTheme.backgroundColor, const Color(0xFF121212));
      expect(contrast.appBarTheme.elevation, 0);
      expect(contrast.appBarTheme.iconTheme?.color, Colors.white);
      expect(contrast.appBarTheme.titleTextStyle?.color, Colors.white);
      expect(contrast.appBarTheme.titleTextStyle?.fontWeight, FontWeight.bold);

      // CardTheme
      expect(contrast.cardTheme.color, const Color(0xFF121212));

      // DividerTheme
      expect(contrast.dividerTheme.color, Colors.white);
      expect(contrast.dividerTheme.thickness, 1);

      // Typography
      expect(contrast.textTheme.bodyMedium?.fontFamily, 'JetBrains Mono');
    });

    test('AppTheme.darkTheme getter returns catppuccinMocha ThemeData', () {
      final darkDefault = AppTheme.darkTheme;
      final mocha = AppTheme.getThemeData(AppThemeMode.catppuccinMocha);

      expect(darkDefault.brightness, mocha.brightness);
      expect(
        darkDefault.scaffoldBackgroundColor,
        mocha.scaffoldBackgroundColor,
      );
      expect(darkDefault.colorScheme.surface, mocha.colorScheme.surface);
    });
  });

  group('Empirical Challenge 2: SharedPreferences Mock Persistence & Re-instantiation', () {
    test('Defaults to catppuccinMocha when SharedPreferences is empty', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final mode = container.read(appThemeProvider);
      expect(mode, AppThemeMode.catppuccinMocha);
    });

    test('setTheme updates state and persists all 3 theme IDs to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(appThemeProvider.notifier);

      // Switch to Light Latte
      await notifier.setTheme(AppThemeMode.lightLatte);
      expect(container.read(appThemeProvider), AppThemeMode.lightLatte);
      var prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(kAppThemeKey), 'light_latte');

      // Switch to High Contrast
      await notifier.setTheme(AppThemeMode.highContrast);
      expect(container.read(appThemeProvider), AppThemeMode.highContrast);
      prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(kAppThemeKey), 'high_contrast');

      // Switch to Catppuccin Mocha
      await notifier.setTheme(AppThemeMode.catppuccinMocha);
      expect(container.read(appThemeProvider), AppThemeMode.catppuccinMocha);
      prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(kAppThemeKey), 'catppuccin_mocha');
    });

    test('Persistence across fresh ProviderContainer instantiations', () async {
      // Test restoring Light Latte
      SharedPreferences.setMockInitialValues({kAppThemeKey: 'light_latte'});
      var container = ProviderContainer();
      await container.read(appThemeProvider.notifier).loadFromPrefs();
      expect(container.read(appThemeProvider), AppThemeMode.lightLatte);
      container.dispose();

      // Test restoring High Contrast
      SharedPreferences.setMockInitialValues({kAppThemeKey: 'high_contrast'});
      container = ProviderContainer();
      await container.read(appThemeProvider.notifier).loadFromPrefs();
      expect(container.read(appThemeProvider), AppThemeMode.highContrast);
      container.dispose();

      // Test restoring Catppuccin Mocha
      SharedPreferences.setMockInitialValues({kAppThemeKey: 'catppuccin_mocha'});
      container = ProviderContainer();
      await container.read(appThemeProvider.notifier).loadFromPrefs();
      expect(container.read(appThemeProvider), AppThemeMode.catppuccinMocha);
      container.dispose();
    });

    testWidgets('Widget tree dynamic theme updates via appThemeProvider', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, child) {
              final mode = ref.watch(appThemeProvider);
              final themeData = AppTheme.getThemeData(mode);
              return MaterialApp(
                theme: themeData,
                home: Builder(
                  builder: (ctx) => Scaffold(
                    body: Text(
                      'Theme: ${mode.displayName}',
                      style: TextStyle(
                        color: Theme.of(ctx).colorScheme.brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

      // Initially Mocha (Dark)
      expect(find.text('Theme: Catppuccin Mocha'), findsOneWidget);

      // Switch to Light Latte
      await container.read(appThemeProvider.notifier).setTheme(AppThemeMode.lightLatte);
      await tester.pumpAndSettle();
      expect(find.text('Theme: Light (Catppuccin Latte)'), findsOneWidget);

      // Switch to High Contrast
      await container.read(appThemeProvider.notifier).setTheme(AppThemeMode.highContrast);
      await tester.pumpAndSettle();
      expect(find.text('Theme: High Contrast Dark'), findsOneWidget);
    });
  });

  group('Empirical Challenge 3: Rapid Toggling & Fallback Handling', () {
    test('Rapid theme toggling does not cause race conditions or corruption', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(appThemeProvider.notifier);
      final modes = [
        AppThemeMode.catppuccinMocha,
        AppThemeMode.lightLatte,
        AppThemeMode.highContrast,
      ];

      // Perform 60 rapid toggles
      for (int i = 0; i < 60; i++) {
        final targetMode = modes[i % modes.length];
        await notifier.setTheme(targetMode);
        expect(container.read(appThemeProvider), targetMode);
      }

      // Final state check
      final finalMode = modes[59 % modes.length]; // 59 % 3 = 2 -> highContrast
      expect(container.read(appThemeProvider), finalMode);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(kAppThemeKey), finalMode.id);
    });

    test('Invalid stored theme strings fallback gracefully to catppuccinMocha', () async {
      final invalidStrings = [
        'unknown_theme',
        'invalid_catppuccin',
        '',
        'LIGHT_LATTE', // incorrect case
        'CATPPUCCIN_MOCHA',
        '12345',
        '   ',
        'null',
      ];

      for (final invalidStr in invalidStrings) {
        SharedPreferences.setMockInitialValues({kAppThemeKey: invalidStr});
        final container = ProviderContainer();

        await container.read(appThemeProvider.notifier).loadFromPrefs();
        final mode = container.read(appThemeProvider);

        expect(
          mode,
          AppThemeMode.catppuccinMocha,
          reason: 'Failed to fallback to catppuccinMocha for invalid theme string: "$invalidStr"',
        );

        container.dispose();
      }
    });

    test('Missing or null preference key defaults safely to catppuccinMocha', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(appThemeProvider.notifier).loadFromPrefs();
      expect(container.read(appThemeProvider), AppThemeMode.catppuccinMocha);
    });
  });
}
