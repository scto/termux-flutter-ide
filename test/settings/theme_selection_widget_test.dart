import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:termux_flutter_ide/settings/settings_page.dart';
import 'package:termux_flutter_ide/settings/settings_providers.dart';
import 'package:termux_flutter_ide/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildSettingsWidget(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        home: SettingsPage(),
      ),
    );
  }

  group('SettingsPage Theme Selection Widget Tests', () {
    testWidgets('displays App Theme selection section with all modes',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildSettingsWidget(container));
      await tester.pumpAndSettle();

      expect(find.text('App theme'), findsOneWidget);
      expect(find.text('Catppuccin Mocha'), findsOneWidget);
      expect(find.text('Light (Catppuccin Latte)'), findsOneWidget);
      expect(find.text('High Contrast Dark'), findsOneWidget);
    });

    testWidgets('tapping Light theme updates appThemeProvider state',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildSettingsWidget(container));
      await tester.pumpAndSettle();

      expect(container.read(appThemeProvider), AppThemeMode.catppuccinMocha);

      // Tap Light theme radio tile
      final lightThemeTile = find.text('Light (Catppuccin Latte)');
      await tester.tap(lightThemeTile);
      await tester.pumpAndSettle();

      expect(container.read(appThemeProvider), AppThemeMode.lightLatte);
    });

    testWidgets('tapping High Contrast Dark updates appThemeProvider state',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(buildSettingsWidget(container));
      await tester.pumpAndSettle();

      final contrastTile = find.text('High Contrast Dark');
      await tester.tap(contrastTile);
      await tester.pumpAndSettle();

      expect(container.read(appThemeProvider), AppThemeMode.highContrast);
    });
  });
}
