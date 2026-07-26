import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/editor/completion/snippet_parser.dart';

void main() {
  group('SnippetParser Tests', () {
    test('expands plain text snippet with no placeholders', () {
      const raw = "import 'package:flutter/material.dart';";
      final result = SnippetParser.expand(raw);

      expect(result.cleanText, "import 'package:flutter/material.dart';");
      expect(result.selectionStart, 39);
      expect(result.selectionEnd, 39);
    });

    test('expands \${1:default} placeholder and sets selection range', () {
      const raw = 'class \${1:MyWidget} extends StatelessWidget {}';
      final result = SnippetParser.expand(raw);

      expect(result.cleanText, 'class MyWidget extends StatelessWidget {}');
      expect(result.selectionStart, 6);
      expect(result.selectionEnd, 14); // 'MyWidget'.length == 8 -> 6 + 8 = 14
    });

    test('expands \$1 placeholder without default text', () {
      const raw = 'void initState() {\n  super.initState();\n  \$1\n}';
      final result = SnippetParser.expand(raw);

      expect(result.cleanText, 'void initState() {\n  super.initState();\n  \n}');
      expect(result.selectionStart, 42);
      expect(result.selectionEnd, 42);
    });

    test('expands \${0:Container()} when no \$1 is present', () {
      const raw = 'return \${0:Container()};';
      final result = SnippetParser.expand(raw);

      expect(result.cleanText, 'return Container();');
      expect(result.selectionStart, 7);
      expect(result.selectionEnd, 18);
    });

    test('handles repeated placeholder index by sharing default value', () {
      const raw = 'class \${1:WidgetA} extends \${1:WidgetA} {}';
      final result = SnippetParser.expand(raw);

      expect(result.cleanText, 'class WidgetA extends WidgetA {}');
      expect(result.selectionStart, 6);
      expect(result.selectionEnd, 13);
    });

    test('handles empty raw snippet string', () {
      final result = SnippetParser.expand('');
      expect(result.cleanText, '');
      expect(result.selectionStart, 0);
      expect(result.selectionEnd, 0);
    });
  });
}
