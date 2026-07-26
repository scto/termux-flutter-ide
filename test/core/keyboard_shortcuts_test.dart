import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/core/keyboard_shortcuts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Keyboard Shortcuts Mappings (buildShortcuts)', () {
    final shortcuts = buildShortcuts();

    test('Save: Ctrl+S maps to SaveFileIntent', () {
      const activator =
          SingleActivator(LogicalKeyboardKey.keyS, control: true);
      expect(shortcuts[activator], isA<SaveFileIntent>());
    });

    test('Run: Ctrl+R & F5 map to RunIntent', () {
      const ctrlR =
          SingleActivator(LogicalKeyboardKey.keyR, control: true);
      const f5 = SingleActivator(LogicalKeyboardKey.f5);
      expect(shortcuts[ctrlR], isA<RunIntent>());
      expect(shortcuts[f5], isA<RunIntent>());
    });

    test('Build: Ctrl+Shift+B maps to BuildApkIntent', () {
      const ctrlShiftB = SingleActivator(LogicalKeyboardKey.keyB,
          control: true, shift: true);
      expect(shortcuts[ctrlShiftB], isA<BuildApkIntent>());
    });

    test('Find: Ctrl+F maps to FindIntent', () {
      const ctrlF =
          SingleActivator(LogicalKeyboardKey.keyF, control: true);
      expect(shortcuts[ctrlF], isA<FindIntent>());
    });

    test('Project Search: Ctrl+Shift+F maps to ProjectSearchIntent', () {
      const ctrlShiftF = SingleActivator(LogicalKeyboardKey.keyF,
          control: true, shift: true);
      expect(shortcuts[ctrlShiftF], isA<ProjectSearchIntent>());
    });

    test('Replace: Ctrl+H maps to ReplaceIntent', () {
      const ctrlH =
          SingleActivator(LogicalKeyboardKey.keyH, control: true);
      expect(shortcuts[ctrlH], isA<ReplaceIntent>());
    });

    test('Undo: Ctrl+Z maps to UndoIntent', () {
      const ctrlZ =
          SingleActivator(LogicalKeyboardKey.keyZ, control: true);
      expect(shortcuts[ctrlZ], isA<UndoIntent>());
    });

    test('Redo: Ctrl+Y & Ctrl+Shift+Z map to RedoIntent', () {
      const ctrlY =
          SingleActivator(LogicalKeyboardKey.keyY, control: true);
      const ctrlShiftZ = SingleActivator(LogicalKeyboardKey.keyZ,
          control: true, shift: true);
      expect(shortcuts[ctrlY], isA<RedoIntent>());
      expect(shortcuts[ctrlShiftZ], isA<RedoIntent>());
    });
  });

  group('Keyboard Shortcut Actions Dispatching (buildActions)', () {
    testWidgets('Action callbacks are triggered when Intent action is invoked',
        (tester) async {
      var saveCalled = false;
      var runCalled = false;
      var buildCalled = false;
      var findCalled = false;
      var projectSearchCalled = false;
      var replaceCalled = false;
      var undoCalled = false;
      var redoCalled = false;

      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(keyboardCallbacksProvider.notifier).set(
            KeyboardShortcutCallbacks(
              onSave: () => saveCalled = true,
              onRun: () => runCalled = true,
              onBuild: () => buildCalled = true,
              onFind: () => findCalled = true,
              onProjectSearch: () => projectSearchCalled = true,
              onReplace: () => replaceCalled = true,
              onUndo: () => undoCalled = true,
              onRedo: () => redoCalled = true,
            ),
          );

      WidgetRef? widgetRef;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, child) {
              widgetRef = ref;
              return const SizedBox();
            },
          ),
        ),
      );

      final actions = buildActions(widgetRef!);

      final saveAction = actions[SaveFileIntent];
      expect(saveAction, isNotNull);
      saveAction!.invoke(const SaveFileIntent());
      expect(saveCalled, isTrue);

      final runAction = actions[RunIntent];
      expect(runAction, isNotNull);
      runAction!.invoke(const RunIntent());
      expect(runCalled, isTrue);

      final buildAction = actions[BuildApkIntent];
      expect(buildAction, isNotNull);
      buildAction!.invoke(const BuildApkIntent());
      expect(buildCalled, isTrue);

      final findAction = actions[FindIntent];
      expect(findAction, isNotNull);
      findAction!.invoke(const FindIntent());
      expect(findCalled, isTrue);

      final projectSearchAction = actions[ProjectSearchIntent];
      expect(projectSearchAction, isNotNull);
      projectSearchAction!.invoke(const ProjectSearchIntent());
      expect(projectSearchCalled, isTrue);

      final replaceAction = actions[ReplaceIntent];
      expect(replaceAction, isNotNull);
      replaceAction!.invoke(const ReplaceIntent());
      expect(replaceCalled, isTrue);

      final undoAction = actions[UndoIntent];
      expect(undoAction, isNotNull);
      undoAction!.invoke(const UndoIntent());
      expect(undoCalled, isTrue);

      final redoAction = actions[RedoIntent];
      expect(redoAction, isNotNull);
      redoAction!.invoke(const RedoIntent());
      expect(redoCalled, isTrue);
    });
  });
}
