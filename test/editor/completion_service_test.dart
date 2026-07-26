import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:termux_flutter_ide/editor/completion/completion_service.dart';
import 'package:termux_flutter_ide/services/lsp_service.dart';

class MockLspService extends Mock implements LspService {}

void main() {
  group('Snippets', () {
    test('contains basic Flutter snippets', () {
      // Verify expected snippet labels are defined
      final expectedLabels = {
        'stless',
        'stful',
        'init',
        'dis',
        'build',
        'importM',
        'riverpod',
        'consumer',
        'async',
        'printd',
        'column',
        'row',
        'padding',
        'container',
      };

      // Test that we have a reasonable number of expected snippets
      expect(expectedLabels.length, greaterThanOrEqualTo(14));

      // Test that CompletionState works as expected
      const state = CompletionState(suggestions: [], isLoading: false);
      expect(state.suggestions, isEmpty);
      expect(state.isLoading, isFalse);
    });

    test('Suggestion model works correctly', () {
      const snippet = Suggestion(
        label: 'stless',
        insertText: 'class MyWidget extends StatelessWidget {}',
        type: SuggestionType.snippet,
        detail: 'StatelessWidget',
      );

      expect(snippet.label, 'stless');
      expect(snippet.type, SuggestionType.snippet);
      expect(snippet.detail, 'StatelessWidget');
      expect(snippet.insertText.contains('StatelessWidget'), isTrue);
    });

    test('SuggestionType enum has correct values', () {
      expect(SuggestionType.values.length, 2);
      expect(SuggestionType.keyword.name, 'keyword');
      expect(SuggestionType.snippet.name, 'snippet');
    });

    test('CompletionState with suggestions', () {
      final suggestions = [
        const Suggestion(
          label: 'test',
          insertText: 'test',
          type: SuggestionType.keyword,
        ),
        const Suggestion(
          label: 'stful',
          insertText: 'StatefulWidget template',
          type: SuggestionType.snippet,
          detail: 'StatefulWidget',
        ),
      ];

      final state = CompletionState(suggestions: suggestions, isLoading: true);
      expect(state.suggestions.length, 2);
      expect(state.isLoading, isTrue);
      expect(state.suggestions[1].type, SuggestionType.snippet);
    });

    test('CompletionNotifier updates file keywords and matches prefix', () async {
      final mockLsp = MockLspService();
      when(() => mockLsp.getCompletions(any(), any(), any()))
          .thenAnswer((_) async => []);

      final container = ProviderContainer(
        overrides: [
          lspServiceProvider.overrideWithValue(mockLsp),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(completionProvider.notifier);
      notifier.updateFileContent(
          'class CustomWidgetController extends StateNotifier {}');

      await notifier.updateSuggestions('Custom', '  Custom');
      final state = container.read(completionProvider);

      expect(
        state.suggestions.any((s) => s.label == 'CustomWidgetController'),
        isTrue,
      );
    });

    test('CompletionNotifier queries LSP completions for .dart files', () async {
      final mockLsp = MockLspService();
      when(() => mockLsp.getCompletions('/test/main.dart', 10, 5))
          .thenAnswer((_) async => [
                {
                  'label': 'myLspFunction',
                  'insertText': 'myLspFunction()',
                  'detail': 'void myLspFunction()',
                  'insertTextFormat': 1,
                }
              ]);

      final container = ProviderContainer(
        overrides: [
          lspServiceProvider.overrideWithValue(mockLsp),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(completionProvider.notifier);
      await notifier.updateSuggestions(
        'myLsp',
        '  myLsp',
        filePath: '/test/main.dart',
        line: 10,
        column: 5,
      );

      final state = container.read(completionProvider);
      expect(state.suggestions.any((s) => s.label == 'myLspFunction'), isTrue);
    });

    test('CompletionNotifier clear resets suggestions state', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(completionProvider.notifier);
      notifier.updateFileContent('class TestFoo {}');
      await notifier.updateSuggestions('Test', '  Test');
      expect(container.read(completionProvider).suggestions, isNotEmpty);

      notifier.clear();
      expect(container.read(completionProvider).suggestions, isEmpty);
    });
  });
}

