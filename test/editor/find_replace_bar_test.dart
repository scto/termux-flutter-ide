import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/editor/find_replace_bar.dart';

void main() {
  late CodeController controller;
  bool closed = false;

  setUp(() {
    closed = false;
    controller = CodeController(
      text: 'void main() {\n  print("hello world");\n  print("hello flutter");\n}',
    );
  });

  Widget buildTestableWidget() {
    return ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: FindReplaceBar(
            controller: controller,
            onClose: () => closed = true,
          ),
        ),
      ),
    );
  }

  testWidgets('FindReplaceBar renders correctly and performs substring search', (tester) async {
    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);

    // Enter query 'hello'
    await tester.enterText(find.byType(TextField).first, 'hello');
    await tester.pumpAndSettle();

    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('Navigation buttons next/previous update match selection', (tester) async {
    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'hello');
    await tester.pumpAndSettle();

    expect(find.text('1/2'), findsOneWidget);

    // Tap next match button
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
    await tester.pumpAndSettle();

    expect(find.text('2/2'), findsOneWidget);

    // Tap previous match button
    await tester.tap(find.byIcon(Icons.keyboard_arrow_up));
    await tester.pumpAndSettle();

    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('Whole Word and Regex toggles filter matches', (tester) async {
    final testController = CodeController(text: 'cat catch category cat');

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: FindReplaceBar(
              controller: testController,
              onClose: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'cat');
    await tester.pumpAndSettle();

    // 4 matches for 'cat' substring
    expect(find.text('1/4'), findsOneWidget);

    // Toggle Whole Word \b
    await tester.tap(find.text(r'\b'));
    await tester.pumpAndSettle();

    // Only 2 exact word matches for 'cat'
    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('Replace single and Replace All update controller text', (tester) async {
    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    // Expand replace row
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();

    // Enter query 'hello' and replacement 'hi'
    await tester.enterText(find.byType(TextField).first, 'hello');
    await tester.pumpAndSettle();

    final replaceTextField = find.byType(TextField).at(1);
    await tester.enterText(replaceTextField, 'hi');
    await tester.pumpAndSettle();

    // Tap Replace Single
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();

    expect(controller.text.contains('print("hi world")'), true);
    expect(controller.text.contains('print("hello flutter")'), true);

    // Tap Replace All
    await tester.tap(find.text('Replace all'));
    await tester.pumpAndSettle();

    expect(controller.text.contains('print("hi flutter")'), true);
  });

  testWidgets('Escape key closes FindReplaceBar', (tester) async {
    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(closed, true);
  });

  testWidgets('initialShowReplace=true displays replace row initially', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: FindReplaceBar(
              controller: controller,
              initialShowReplace: true,
              onClose: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Replace textfield and buttons should be visible right away
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Replace'), findsOneWidget);
    expect(find.text('Replace all'), findsOneWidget);
  });
}
