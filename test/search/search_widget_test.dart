import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/search/search_widget.dart';
import 'package:termux_flutter_ide/search/search_providers.dart';
import 'package:termux_flutter_ide/editor/editor_request_provider.dart';

void main() {
  Widget buildTestableWidget(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        home: Scaffold(
          body: SearchWidget(),
        ),
      ),
    );
  }

  testWidgets('SearchWidget displays search bar and option toggles', (tester) async {
    final container = ProviderContainer();

    await tester.pumpWidget(buildTestableWidget(container));
    await tester.pump();

    expect(find.text('SEARCH'), findsOneWidget);
    expect(find.text('Search in files...'), findsOneWidget);
    expect(find.text('Aa'), findsOneWidget);
    expect(find.text(r'\b'), findsOneWidget);
    expect(find.text('.*'), findsOneWidget);
  });

  testWidgets('Tapping option toggles updates SearchOptions state', (tester) async {
    final container = ProviderContainer();

    await tester.pumpWidget(buildTestableWidget(container));
    await tester.pump();

    await tester.tap(find.text('Aa'));
    await tester.pump();
    expect(container.read(searchOptionsProvider).isCaseSensitive, true);

    await tester.tap(find.text(r'\b'));
    await tester.pump();
    expect(container.read(searchOptionsProvider).isWholeWord, true);

    await tester.tap(find.text('.*'));
    await tester.pump();
    expect(container.read(searchOptionsProvider).isRegex, true);
  });

  testWidgets('Filter icon toggles include and exclude pattern fields', (tester) async {
    final container = ProviderContainer();

    await tester.pumpWidget(buildTestableWidget(container));
    await tester.pump();

    expect(find.text('files to include (e.g. *.dart)'), findsNothing);

    await tester.tap(find.byIcon(Icons.filter_alt_outlined));
    await tester.pumpAndSettle();

    expect(find.text('files to include (e.g. *.dart)'), findsOneWidget);
    expect(find.text('files to exclude (e.g. *.g.dart)'), findsOneWidget);
  });

  testWidgets('Displays search results with L/C badge and handles collapsible header', (tester) async {
    final container = ProviderContainer(
      overrides: [
        searchResultsProvider.overrideWith((ref) async => [
              SearchResult(
                filePath: '/lib/main.dart',
                lineNumber: 10,
                lineContent: 'void main() {',
                matchText: 'main',
                column: 6,
                matchLength: 4,
              ),
            ]),
      ],
    );

    // Set non-empty query so results view renders
    container.read(searchQueryProvider.notifier).setQuery('main');

    await tester.pumpWidget(buildTestableWidget(container));
    await tester.pumpAndSettle();

    expect(find.text('main.dart'), findsOneWidget);
    expect(find.text('L10, C6'), findsOneWidget);

    // Tap file header to collapse
    await tester.tap(find.text('main.dart'));
    await tester.pumpAndSettle();

    // Result item should be hidden
    expect(find.text('L10, C6'), findsNothing);
  });

  testWidgets('Tapping search result triggers JumpToLineRequest with column', (tester) async {
    EditorRequest? receivedRequest;

    final container = ProviderContainer(
      overrides: [
        searchResultsProvider.overrideWith((ref) async => [
              SearchResult(
                filePath: '/lib/app.dart',
                lineNumber: 25,
                lineContent: 'class MyApp extends StatelessWidget',
                matchText: 'MyApp',
                column: 7,
                matchLength: 5,
              ),
            ]),
      ],
    );

    container.read(searchQueryProvider.notifier).setQuery('MyApp');
    container.listen(editorRequestProvider, (previous, next) {
      receivedRequest = next;
    });

    await tester.pumpWidget(buildTestableWidget(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('L25, C7'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(receivedRequest, isA<JumpToLineRequest>());
    final jumpReq = receivedRequest as JumpToLineRequest;
    expect(jumpReq.filePath, '/lib/app.dart');
    expect(jumpReq.lineNumber, 25);
    expect(jumpReq.column, 7);
  });
}
