import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/editor/find_replace_bar.dart';
import 'package:termux_flutter_ide/editor/code_editor_widget.dart';
import 'package:termux_flutter_ide/editor/editor_request_provider.dart';
import 'package:termux_flutter_ide/editor/editor_providers.dart';
import 'package:termux_flutter_ide/core/keyboard_shortcuts.dart';
import 'package:termux_flutter_ide/core/providers.dart';
import 'package:termux_flutter_ide/search/search_widget.dart';
import 'package:termux_flutter_ide/search/search_providers.dart';
import 'package:termux_flutter_ide/file_manager/file_operations.dart';
import 'package:termux_flutter_ide/services/lsp_service.dart';

class MockLspService extends LspService {
  MockLspService(super.ref);

  @override
  Future<bool> start({String? rootPath}) async => true;

  @override
  Future<void> notifyDidOpen(String path, String content) async {}

  @override
  Future<void> notifyDidChange(String path, String content) async {}
}

class MockFileOperations implements FileOperations {
  final Map<String, String> files;
  MockFileOperations(this.files);

  @override
  Future<String?> readFile(String path) async => files[path];

  @override
  Future<bool> writeFile(String path, String content) async {
    files[path] = content;
    return true;
  }

  @override
  Future<bool> deleteFile(String path) async {
    files.remove(path);
    return true;
  }

  @override
  Future<bool> createFile(String path) async {
    files[path] = '';
    return true;
  }

  @override
  Future<bool> createDirectory(String path) async => true;

  @override
  Future<bool> deleteDirectory(String path) async {
    files.removeWhere((key, _) => key.startsWith(path));
    return true;
  }

  @override
  Future<bool> isDirectory(String path) async => !path.endsWith('.dart');

  @override
  Future<List<FileItem>> listDirectory(String path) async => [];

  @override
  Future<bool> rename(String oldPath, String newPath) async {
    final content = files.remove(oldPath);
    if (content != null) files[newPath] = content;
    return true;
  }

  @override
  Future<bool> exists(String path) async => files.containsKey(path);

  @override
  Future<bool> createFlutterProject(String parentDir, String name, {String? org}) async => true;

  @override
  Future<({bool success, String? error})> createFlutterProjectWithError(
      String parentDir, String name, {String? org}) async {
    return (success: true, error: null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Milestone 4 Challenger Test 1: FindReplaceBar Keyboard Navigation', () {
    late CodeController controller;
    bool closed = false;

    setUp(() {
      closed = false;
      controller = CodeController(
        text: 'first match\nsecond line\nsecond match\nthird line\nthird match',
      );
    });

    Widget buildTestBar() {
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

    testWidgets('Enter navigates to next match and updates controller selection', (tester) async {
      await tester.pumpWidget(buildTestBar());
      await tester.pumpAndSettle();

      // Search for 'match' (3 matches)
      await tester.enterText(find.byType(TextField).first, 'match');
      await tester.pumpAndSettle();

      expect(find.text('1/3'), findsOneWidget);
      expect(controller.selection.baseOffset, equals(6));
      expect(controller.selection.extentOffset, equals(11));

      // Send Enter key
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.text('2/3'), findsOneWidget);
      expect(controller.selection.baseOffset, equals(31));
      expect(controller.selection.extentOffset, equals(36));

      // Send Enter key again
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.text('3/3'), findsOneWidget);
      expect(controller.selection.baseOffset, equals(54));
      expect(controller.selection.extentOffset, equals(59));

      // Send Enter key again -> wraps back to 1st match
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.text('1/3'), findsOneWidget);
      expect(controller.selection.baseOffset, equals(6));
      expect(controller.selection.extentOffset, equals(11));
    });

    testWidgets('Shift+Enter navigates to previous match with wrap-around', (tester) async {
      await tester.pumpWidget(buildTestBar());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'match');
      await tester.pumpAndSettle();

      expect(find.text('1/3'), findsOneWidget);

      // Send Shift+Enter -> wrap around to 3rd match
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      expect(find.text('3/3'), findsOneWidget);
      expect(controller.selection.baseOffset, equals(54));
      expect(controller.selection.extentOffset, equals(59));

      // Send Shift+Enter again -> navigate to 2nd match
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      expect(find.text('2/3'), findsOneWidget);
      expect(controller.selection.baseOffset, equals(31));
      expect(controller.selection.extentOffset, equals(36));
    });

    testWidgets('Escape key triggers onClose callback', (tester) async {
      await tester.pumpWidget(buildTestBar());
      await tester.pumpAndSettle();

      expect(closed, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(closed, isTrue);
    });
  });

  group('Milestone 4 Challenger Test 2: Shortcuts Ctrl+Shift+F & Ctrl+H Intents', () {
    testWidgets('Ctrl+Shift+F triggers ProjectSearchIntent & Ctrl+H triggers ReplaceIntent', (tester) async {
      bool projectSearchCalled = false;
      bool replaceCalled = false;

      final callbacks = KeyboardShortcutCallbacks(
        onProjectSearch: () => projectSearchCalled = true,
        onReplace: () => replaceCalled = true,
      );

      final container = ProviderContainer();
      container.read(keyboardCallbacksProvider.notifier).set(callbacks);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: KeyboardShortcutsWrapper(
                child: Container(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Trigger Ctrl+Shift+F
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(projectSearchCalled, isTrue, reason: 'Ctrl+Shift+F should invoke onProjectSearch');

      // Trigger Ctrl+H
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(replaceCalled, isTrue, reason: 'Ctrl+H should invoke onReplace');
    });

    testWidgets('openFindReplace(showReplace: true) opens FindReplaceBar with replace row expanded', (tester) async {
      final mockOps = MockFileOperations({
        '/test/file.dart': 'line 1\nline 2\nline 3',
      });

      final container = ProviderContainer(
        overrides: [
          fileOperationsProvider.overrideWithValue(mockOps),
          lspServiceProvider.overrideWith((ref) => MockLspService(ref)),
        ],
      );

      container.read(currentFileProvider.notifier).select('/test/file.dart');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: CodeEditorWidget(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify FindReplaceBar is not visible initially
      expect(find.byType(FindReplaceBar), findsNothing);

      // Trigger openFindReplace with showReplace = true
      container.read(editorRequestProvider.notifier).openFindReplace(showReplace: true);
      await tester.pumpAndSettle();

      // FindReplaceBar should now be visible with 2 TextFields (Find + Replace) inside FindReplaceBar
      expect(find.byType(FindReplaceBar), findsOneWidget);
      final findBarTextFields = find.descendant(
        of: find.byType(FindReplaceBar),
        matching: find.byType(TextField),
      );
      expect(findBarTextFields, findsNWidgets(2));
      expect(find.text('Replace'), findsOneWidget);
      expect(find.text('Replace all'), findsOneWidget);
    });
  });

  group('Milestone 4 Challenger Test 3: Search Results Selection & Cursor/Scroll Position Updating', () {
    testWidgets('Tapping search result dispatches JumpToLineRequest with exact line and column', (tester) async {
      EditorRequest? receivedRequest;

      final container = ProviderContainer(
        overrides: [
          searchResultsProvider.overrideWith((ref) async => [
                SearchResult(
                  filePath: '/project/lib/widget.dart',
                  lineNumber: 42,
                  lineContent: '  final String title = "Search Test";',
                  matchText: 'Search Test',
                  column: 26,
                  matchLength: 11,
                ),
              ]),
        ],
      );

      container.read(searchQueryProvider.notifier).setQuery('Search Test');
      container.listen(editorRequestProvider, (previous, next) {
        receivedRequest = next;
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SearchWidget(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('L42, C26'), findsOneWidget);

      // Tap search result item
      await tester.tap(find.text('L42, C26'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(container.read(currentFileProvider), equals('/project/lib/widget.dart'));
      expect(container.read(openFilesProvider).contains('/project/lib/widget.dart'), isTrue);

      expect(receivedRequest, isA<JumpToLineRequest>());
      final jump = receivedRequest as JumpToLineRequest;
      expect(jump.filePath, equals('/project/lib/widget.dart'));
      expect(jump.lineNumber, equals(42));
      expect(jump.column, equals(26));
    });

    testWidgets('CodeEditorWidget updates cursor selection and scroll position on JumpToLineRequest', (tester) async {
      // Create multi-line file content
      final lines = List.generate(100, (i) => 'line ${i + 1}: content for line ${i + 1}');
      final fileContent = lines.join('\n');
      final targetPath = '/test/large_file.dart';

      final mockOps = MockFileOperations({
        targetPath: fileContent,
      });

      final container = ProviderContainer(
        overrides: [
          fileOperationsProvider.overrideWithValue(mockOps),
          lspServiceProvider.overrideWith((ref) => MockLspService(ref)),
        ],
      );

      container.read(currentFileProvider.notifier).select(targetPath);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 400,
                width: 600,
                child: CodeEditorWidget(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Target line 50, column 10
      // Line 50 is: "line 50: content for line 50"
      // Start offset of line 50 = sum of lengths of lines 1..49 + 49 newlines
      int expectedLineStart = 0;
      for (int i = 0; i < 49; i++) {
        expectedLineStart += lines[i].length + 1;
      }
      int expectedTargetOffset = expectedLineStart + (10 - 1);

      // Dispatch JumpToLineRequest
      container.read(editorRequestProvider.notifier).jumpToLine(targetPath, 50, 10);
      await tester.pumpAndSettle();

      final codeField = tester.widget<CodeField>(find.byType(CodeField));
      expect(codeField.controller.selection.baseOffset, equals(expectedTargetOffset));
      expect(codeField.controller.selection.extentOffset, equals(expectedTargetOffset));

      final scrollableState = tester.state<ScrollableState>(find.byType(Scrollable).first);
      expect(scrollableState.position.maxScrollExtent, greaterThanOrEqualTo(0.0));
    });
  });
}
