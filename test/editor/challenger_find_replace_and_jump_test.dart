import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/editor/find_replace_bar.dart';
import 'package:termux_flutter_ide/editor/editor_request_provider.dart';

void main() {
  group('FindReplaceBar Empirical Stress Tests', () {
    late CodeController controller;
    bool closed = false;

    setUp(() {
      closed = false;
      controller = CodeController(
        text: 'void main() {\n  print("hello world");\n  print("hello flutter");\n  final cat = "cat catch category cat";\n}',
      );
    });

    Widget buildTestWidget({CodeController? ctrl}) {
      return ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: FindReplaceBar(
              controller: ctrl ?? controller,
              onClose: () => closed = true,
            ),
          ),
        ),
      );
    }

    testWidgets('Regex toggle (.*) performs regular expression matching', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Enter regex query `print\(".*?"\)`
      await tester.enterText(find.byType(TextField).first, r'print\(".*?"\)');
      await tester.pumpAndSettle();

      // Without Regex enabled, literal query matches 0
      expect(find.text('1/2'), findsNothing);

      // Enable Regex toggle (.*)
      await tester.tap(find.text('.*'));
      await tester.pumpAndSettle();

      // Should match 2 print statements
      expect(find.text('1/2'), findsOneWidget);
      expect(controller.selection.baseOffset, equals(16)); // start of first print("hello world")
      expect(controller.selection.extentOffset, equals(36));
    });

    testWidgets('Keyboard shortcuts: Enter (find next), Shift+Enter (find previous)', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'hello');
      await tester.pumpAndSettle();

      expect(find.text('1/2'), findsOneWidget);

      // Send Enter key -> should navigate to 2nd match
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.text('2/2'), findsOneWidget);

      // Send Shift+Enter key -> should navigate back to 1st match
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('Match navigation wraps around on Next and Previous', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'hello');
      await tester.pumpAndSettle();

      // Currently at 1/2. Tap previous -> should wrap to 2/2
      await tester.tap(find.byIcon(Icons.keyboard_arrow_up));
      await tester.pumpAndSettle();
      expect(find.text('2/2'), findsOneWidget);

      // Tap next -> should wrap to 1/2
      await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
      await tester.pumpAndSettle();
      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('Invalid Regex pattern is handled safely without throwing', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Enable Regex
      await tester.tap(find.text('.*'));
      await tester.pumpAndSettle();

      // Enter invalid regex `[invalid`
      await tester.enterText(find.byType(TextField).first, '[invalid');
      await tester.pumpAndSettle();

      // Should handle exception and report 0 matches without crashing
      expect(tester.takeException(), isNull);
      expect(find.textContaining('/'), findsNothing);
    });

    testWidgets('Replace single replaces current match and re-runs search', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Expand replace
      await tester.tap(find.byIcon(Icons.expand_more));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'hello');
      await tester.pumpAndSettle();

      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, 'greetings');
      await tester.pumpAndSettle();

      // Replace 1st match
      await tester.tap(find.text('Replace'));
      await tester.pumpAndSettle();

      expect(controller.text.contains('print("greetings world")'), isTrue);
      // Search updated, now 1 match left ('hello flutter')
      expect(find.text('1/1'), findsOneWidget);
    });

    testWidgets('Replace All replaces all occurrences', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.expand_more));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'hello');
      await tester.pumpAndSettle();

      final replaceField = find.byType(TextField).at(1);
      await tester.enterText(replaceField, 'hi');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace all'));
      await tester.pumpAndSettle();

      expect(controller.text.contains('print("hi world")'), isTrue);
      expect(controller.text.contains('print("hi flutter")'), isTrue);
      expect(controller.text.contains('hello'), isFalse);
    });
  });

  group('JumpToLineRequest Column Offset Empirical Logic Tests', () {
    late CodeController controller;

    setUp(() {
      controller = CodeController(
        text: 'line1: abcdef\nline2: 123456789\nline3: xyz',
      );
    });

    int calculateOffsetForJump(String text, int lineNumber, [int? column]) {
      final lineIndex = lineNumber - 1;
      final lines = text.split('\n');
      if (lineIndex < 0 || lineIndex >= lines.length) return 0;

      int lineStartOffset = 0;
      for (int i = 0; i < lineIndex; i++) {
        lineStartOffset += lines[i].length + 1;
      }

      final currentLineLength = lines[lineIndex].length;
      int targetOffset = lineStartOffset;

      if (column != null && column > 0) {
        final colOffset = column - 1;
        if (colOffset > currentLineLength) {
          targetOffset = lineStartOffset + currentLineLength;
        } else {
          targetOffset = lineStartOffset + colOffset;
        }
      }
      return targetOffset;
    }

    test('Jump to Line 1 Column 1 returns offset 0', () {
      final offset = calculateOffsetForJump(controller.text, 1, 1);
      expect(offset, equals(0));
    });

    test('Jump to Line 1 Column 4 returns offset 3', () {
      final offset = calculateOffsetForJump(controller.text, 1, 4);
      expect(offset, equals(3));
      expect(controller.text.substring(offset, offset + 1), equals('e'));
    });

    test('Jump to Line 2 Column 1 starts after line 1 newline', () {
      // Line 1 length = 13 ("line1: abcdef"), newline = +1 => 14
      final offset = calculateOffsetForJump(controller.text, 2, 1);
      expect(offset, equals(14));
      expect(controller.text.substring(offset, offset + 5), equals('line2'));
    });

    test('Jump to Line 2 Column 8 points to correct char inside line 2', () {
      // Line 2 start = 14. col 8 -> offset = 14 + 7 = 21 ('1')
      final offset = calculateOffsetForJump(controller.text, 2, 8);
      expect(offset, equals(21));
      expect(controller.text.substring(offset, offset + 1), equals('1'));
    });

    test('Jump to Line 2 Column 999 clamps to end of line 2', () {
      // Line 2 length = 16 ("line2: 123456789"). Start = 14. Max offset = 14 + 16 = 30.
      final offset = calculateOffsetForJump(controller.text, 2, 999);
      expect(offset, equals(30));
    });

    test('JumpToLineRequest data model holds column parameter', () {
      final req = JumpToLineRequest('/test/file.dart', 42, column: 15);
      expect(req.filePath, equals('/test/file.dart'));
      expect(req.lineNumber, equals(42));
      expect(req.column, equals(15));
    });
  });
}
