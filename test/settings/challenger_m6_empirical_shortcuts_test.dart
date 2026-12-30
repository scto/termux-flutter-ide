import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/core/keyboard_shortcuts.dart';
import 'package:termux_flutter_ide/editor/keyboard_shortcuts_dialog.dart';
import 'package:termux_flutter_ide/settings/shortcut_viewer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Requirement 1: ShortcutViewer UI, Section Headers, Filtering & Clear Button', () {
    Widget buildViewerApp() {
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

    testWidgets('R1.1: Displays all 4 category section headers and initial shortcut items', (tester) async {
      await tester.pumpWidget(buildViewerApp());

      // Verify all 4 category headers
      expect(find.text('File'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Navigation'), findsOneWidget);
      expect(find.text('Debug & build'), findsOneWidget);

      // Verify sample shortcut items from different categories
      expect(find.text('Ctrl + S'), findsOneWidget);
      expect(find.text('Save file'), findsOneWidget);

      expect(find.text('Ctrl + Shift + F'), findsOneWidget);
      expect(find.text('Search project'), findsOneWidget);

      expect(find.text('F12'), findsOneWidget);
      expect(find.text('Go to definition'), findsOneWidget);

      expect(find.text('Ctrl + Shift + B'), findsOneWidget);
      expect(find.text('Build APK'), findsOneWidget);
    });

    testWidgets('R1.2: Search filter text input filters items by key, description, category and handles empty state', (tester) async {
      await tester.pumpWidget(buildViewerApp());

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      // Search by description: "Search project"
      await tester.enterText(textField, 'Search project');
      await tester.pumpAndSettle();

      expect(find.text('Ctrl + Shift + F'), findsOneWidget);
      expect(find.widgetWithText(Row, 'Search project'), findsOneWidget);
      expect(find.text('Save file'), findsNothing);
      expect(find.text('File'), findsNothing);

      // Search by key (case-insensitive): "ctrl + z"
      await tester.enterText(textField, 'ctrl + z');
      await tester.pumpAndSettle();

      expect(find.text('Ctrl + Z'), findsOneWidget);
      expect(find.widgetWithText(Row, 'Undo'), findsOneWidget);
      expect(find.text('Build APK'), findsNothing);

      // Non-matching search query -> Empty state
      await tester.enterText(textField, 'non_existent_query_999');
      await tester.pumpAndSettle();

      expect(find.text('No matching shortcuts found'), findsOneWidget);
      expect(find.text('File'), findsNothing);
      expect(find.text('Edit'), findsNothing);
    });

    testWidgets('R1.3: Clear search button toggles visibility and clears query when tapped', (tester) async {
      await tester.pumpWidget(buildViewerApp());

      final textField = find.byType(TextField);

      // Initially clear button is hidden
      expect(find.byIcon(Icons.clear), findsNothing);

      // Type text into search
      await tester.enterText(textField, 'Undo');
      await tester.pumpAndSettle();

      // Clear button is now visible
      final clearButton = find.byIcon(Icons.clear);
      expect(clearButton, findsOneWidget);
      expect(find.text('Ctrl + Z'), findsOneWidget);
      expect(find.text('Save file'), findsNothing);

      // Tap clear button
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      // Query cleared, clear button hidden, all items restored
      expect(find.byIcon(Icons.clear), findsNothing);
      expect(find.text('Ctrl + S'), findsOneWidget);
      expect(find.text('Save file'), findsOneWidget);
      expect(find.text('File'), findsOneWidget);
      expect(find.text('Debug & build'), findsOneWidget);
    });
  });

  group('Requirement 2: keyboard_shortcuts.dart Key Binding Mappings & Action Dispatching', () {
    test('R2.1: Key activators map correctly to expected Intents in buildShortcuts()', () {
      final shortcuts = buildShortcuts();

      // 1. Save: Ctrl+S -> SaveFileIntent
      const ctrlS = SingleActivator(LogicalKeyboardKey.keyS, control: true);
      expect(shortcuts[ctrlS], isA<SaveFileIntent>());

      // 2. Undo: Ctrl+Z -> UndoIntent
      const ctrlZ = SingleActivator(LogicalKeyboardKey.keyZ, control: true);
      expect(shortcuts[ctrlZ], isA<UndoIntent>());

      // 3. Redo: Ctrl+Y & Ctrl+Shift+Z -> RedoIntent
      const ctrlY = SingleActivator(LogicalKeyboardKey.keyY, control: true);
      const ctrlShiftZ = SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true);
      expect(shortcuts[ctrlY], isA<RedoIntent>());
      expect(shortcuts[ctrlShiftZ], isA<RedoIntent>());

      // 4. Find: Ctrl+F -> FindIntent
      const ctrlF = SingleActivator(LogicalKeyboardKey.keyF, control: true);
      expect(shortcuts[ctrlF], isA<FindIntent>());

      // 5. Replace: Ctrl+H -> ReplaceIntent
      const ctrlH = SingleActivator(LogicalKeyboardKey.keyH, control: true);
      expect(shortcuts[ctrlH], isA<ReplaceIntent>());

      // 6. Project Search: Ctrl+Shift+F -> ProjectSearchIntent
      const ctrlShiftF = SingleActivator(LogicalKeyboardKey.keyF, control: true, shift: true);
      expect(shortcuts[ctrlShiftF], isA<ProjectSearchIntent>());

      // 7. Build: Ctrl+Shift+B -> BuildApkIntent
      const ctrlShiftB = SingleActivator(LogicalKeyboardKey.keyB, control: true, shift: true);
      expect(shortcuts[ctrlShiftB], isA<BuildApkIntent>());

      // 8. Run: Ctrl+R & F5 -> RunIntent
      const ctrlR = SingleActivator(LogicalKeyboardKey.keyR, control: true);
      const f5 = SingleActivator(LogicalKeyboardKey.f5);
      expect(shortcuts[ctrlR], isA<RunIntent>());
      expect(shortcuts[f5], isA<RunIntent>());
    });

    testWidgets('R2.2: KeyboardShortcutsWrapper dispatches key events to registered callbacks for all 8 operations', (tester) async {
      bool saveCalled = false;
      bool undoCalled = false;
      bool redoCalled = false;
      bool findCalled = false;
      bool replaceCalled = false;
      bool projectSearchCalled = false;
      bool buildCalled = false;
      bool runCalled = false;

      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(keyboardCallbacksProvider.notifier).set(
        KeyboardShortcutCallbacks(
          onSave: () => saveCalled = true,
          onUndo: () => undoCalled = true,
          onRedo: () => redoCalled = true,
          onFind: () => findCalled = true,
          onReplace: () => replaceCalled = true,
          onProjectSearch: () => projectSearchCalled = true,
          onBuild: () => buildCalled = true,
          onRun: () => runCalled = true,
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: KeyboardShortcutsWrapper(
                child: TextField(
                  autofocus: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Test 1: Save (Ctrl+S)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(saveCalled, isTrue, reason: 'Ctrl+S should invoke onSave');

      // Test 2: Undo (Ctrl+Z)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(undoCalled, isTrue, reason: 'Ctrl+Z should invoke onUndo');

      // Test 3: Redo (Ctrl+Y)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyY);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(redoCalled, isTrue, reason: 'Ctrl+Y should invoke onRedo');

      // Test 3b: Redo (Ctrl+Shift+Z)
      redoCalled = false;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(redoCalled, isTrue, reason: 'Ctrl+Shift+Z should invoke onRedo');

      // Test 4: Find (Ctrl+F)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(findCalled, isTrue, reason: 'Ctrl+F should invoke onFind');

      // Test 5: Replace (Ctrl+H)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(replaceCalled, isTrue, reason: 'Ctrl+H should invoke onReplace');

      // Test 6: Project Search (Ctrl+Shift+F)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(projectSearchCalled, isTrue, reason: 'Ctrl+Shift+F should invoke onProjectSearch');

      // Test 7: Build (Ctrl+Shift+B)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(buildCalled, isTrue, reason: 'Ctrl+Shift+B should invoke onBuild');

      // Test 8a: Run (Ctrl+R)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(runCalled, isTrue, reason: 'Ctrl+R should invoke onRun');

      // Test 8b: Run (F5)
      runCalled = false;
      await tester.sendKeyEvent(LogicalKeyboardKey.f5);
      await tester.pumpAndSettle();
      expect(runCalled, isTrue, reason: 'F5 should invoke onRun');
    });
  });

  group('Requirement 3: Keyboard Shortcut Dialog Popup & Escape Dismissal', () {
    testWidgets('R3.1: showKeyboardShortcutsDialog displays bottom sheet with ShortcutViewer', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () => showKeyboardShortcutsDialog(context),
                  child: const Text('Open Shortcuts'),
                );
              },
            ),
          ),
        ),
      );

      // Verify dialog is not present initially
      expect(find.text('Keyboard Shortcuts'), findsNothing);

      // Tap button to open dialog
      await tester.tap(find.text('Open Shortcuts'));
      await tester.pumpAndSettle();

      // Verify dialog title and contents are displayed
      expect(find.text('Keyboard Shortcuts'), findsOneWidget);
      expect(find.byType(ShortcutViewer), findsOneWidget);
      expect(find.text('File'), findsOneWidget);
    });

    testWidgets('R3.2: Keyboard shortcut dialog handles Escape dismissal', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () => showKeyboardShortcutsDialog(context),
                  child: const Text('Open Shortcuts'),
                );
              },
            ),
          ),
        ),
      );

      // Open dialog
      await tester.tap(find.text('Open Shortcuts'));
      await tester.pumpAndSettle();
      expect(find.text('Keyboard Shortcuts'), findsOneWidget);

      // Dismiss dialog via Escape key event
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      // Verify dialog is dismissed
      expect(find.text('Keyboard Shortcuts'), findsNothing);
      expect(find.byType(ShortcutViewer), findsNothing);
    });
  });
}
