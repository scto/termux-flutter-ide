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
      expect(find.text('檔案'), findsOneWidget);
      expect(find.text('編輯'), findsOneWidget);
      expect(find.text('導航'), findsOneWidget);
      expect(find.text('除錯與建置'), findsOneWidget);

      // Check specific shortcut items
      expect(find.text('Ctrl + S'), findsOneWidget);
      expect(find.text('儲存檔案'), findsOneWidget);

      expect(find.text('Ctrl + Shift + B'), findsOneWidget);
      expect(find.text('建置 APK'), findsOneWidget);
    });

    testWidgets('filters shortcuts dynamically based on search query',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      // Search for '建置'
      await tester.enterText(textField, '建置');
      await tester.pumpAndSettle();

      // Only '除錯與建置' category item should be visible
      expect(find.text('Ctrl + Shift + B'), findsOneWidget);
      expect(find.text('建置 APK'), findsOneWidget);

      // '檔案' items should be hidden
      expect(find.text('Ctrl + S'), findsNothing);
      expect(find.text('儲存檔案'), findsNothing);

      // Clear search
      final clearButton = find.byIcon(Icons.clear);
      expect(clearButton, findsOneWidget);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      // All categories restored
      expect(find.text('Ctrl + S'), findsOneWidget);
      expect(find.text('檔案'), findsOneWidget);
    });

    testWidgets('displays empty state message when no shortcuts match',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final textField = find.byType(TextField);
      await tester.enterText(textField, 'xyzNonExistentKey123');
      await tester.pumpAndSettle();

      expect(find.text('沒有找到符合的快捷鍵'), findsOneWidget);
    });
  });
}
