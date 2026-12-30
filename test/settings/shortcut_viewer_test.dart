import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/settings/shortcut_viewer.dart';

void main() {
  Widget buildTestWidget() {
    return const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: ShortcutViewer(),
          ),
        ),
      ),
    );
  }

  group('ShortcutViewer Widget Tests', () {
    testWidgets('renders category headers and key hints', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      // Check category headers
      expect(find.text('File'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Navigation'), findsOneWidget);
      expect(find.text('Debug & build'), findsOneWidget);

      // Check specific shortcut items
      expect(find.text('Ctrl + S'), findsOneWidget);
      expect(find.text('Save file'), findsOneWidget);

      expect(find.text('Ctrl + Shift + B'), findsOneWidget);
      expect(find.text('Build APK'), findsOneWidget);
    });

    testWidgets('filters shortcuts dynamically based on search query',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      // Search for 'build'
      await tester.enterText(textField, 'build');
      await tester.pumpAndSettle();

      // Only items of the 'Debug & build' category should be visible
      expect(find.text('Ctrl + Shift + B'), findsOneWidget);
      expect(find.text('Build APK'), findsOneWidget);

      // 'File' items should be hidden
      expect(find.text('Ctrl + S'), findsNothing);
      expect(find.text('Save file'), findsNothing);

      // Clear search
      final clearButton = find.byIcon(Icons.clear);
      expect(clearButton, findsOneWidget);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      // All categories restored
      expect(find.text('Ctrl + S'), findsOneWidget);
      expect(find.text('File'), findsOneWidget);
    });

    testWidgets('displays empty state message when no shortcuts match',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final textField = find.byType(TextField);
      await tester.enterText(textField, 'xyzNonExistentKey123');
      await tester.pumpAndSettle();

      expect(find.text('No matching shortcuts found'), findsOneWidget);
    });
  });
}
