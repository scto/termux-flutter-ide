import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/editor/hover_tooltip_widget.dart';

void main() {
  group('HoverTooltip Tests', () {
    test('extractHoverContent parses String content', () {
      expect(extractHoverContent('String name'), 'String name');
    });

    test('extractHoverContent parses Map markdown content', () {
      final mapContent = {
        'kind': 'markdown',
        'value': '```dart\nString name\n```',
      };
      expect(extractHoverContent(mapContent), '```dart\nString name\n```');
    });

    test('extractHoverContent parses List content', () {
      final listContent = [
        {'kind': 'markdown', 'value': 'int count'},
        'The total count value',
      ];
      expect(
        extractHoverContent(listContent),
        'int count\n\nThe total count value',
      );
    });

    test('extractHoverContent handles null', () {
      expect(extractHoverContent(null), 'No hover information');
    });

    testWidgets('HoverTooltipWidget renders title and content correctly',
        (WidgetTester tester) async {
      bool closed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HoverTooltipWidget(
              content: 'void main()',
              onClose: () {
                closed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Quick Info'), findsOneWidget);
      expect(find.text('void main()'), findsOneWidget);

      final closeButton = find.byIcon(Icons.close);
      expect(closeButton, findsOneWidget);

      await tester.tap(closeButton);
      expect(closed, isTrue);
    });
  });
}
