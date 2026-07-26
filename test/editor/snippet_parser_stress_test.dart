import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/editor/completion/snippet_parser.dart';

void main() {
  group('SnippetParser Stress Tests', () {
    test('nested placeholders - outer with inner placeholder', () {
      const input = r'${1:child: ${2:Container()}}';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals('child: Container()'));
      expect(result.selectionStart, equals(0));
      expect(result.selectionEnd, equals(18));
    });

    test(r'multi-digit tabstops - e.g. ${10:foo}', () {
      const input = r'${10:foo} and ${11:bar}';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals('foo and bar'));
      expect(result.selectionStart, equals(0));
      expect(result.selectionEnd, equals(3));
    });

    test(r'missing default text - $2 and ${2}', () {
      const input = r'hello $2 world ${3}!';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals('hello  world !'));
      expect(result.selectionStart, equals(6));
      expect(result.selectionEnd, equals(6));
    });

    test('empty string input', () {
      const input = '';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals(''));
      expect(result.selectionStart, equals(0));
      expect(result.selectionEnd, equals(0));
    });

    test('no placeholders input', () {
      const input = 'Widget build(BuildContext context)';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals(input));
      expect(result.selectionStart, equals(input.length));
      expect(result.selectionEnd, equals(input.length));
    });

    test('repeated tabstops with default on first', () {
      const input = r'${1:name} = $1;';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals('name = name;'));
      expect(result.selectionStart, equals(0));
      expect(result.selectionEnd, equals(4));
    });

    test('out-of-order tabstops', () {
      const input = r'${2:second} ${1:first}';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals('second first'));
      // lowest positive tabstop is 1 ('first')
      expect(result.selectionStart, equals(7));
      expect(result.selectionEnd, equals(12));
    });

    test('tabstop 0 priority when positive tabstops exist vs when alone', () {
      const inputWithPositive = r'${1:first} $0';
      final res1 = SnippetParser.expand(inputWithPositive);
      expect(res1.cleanText, equals('first '));
      expect(res1.selectionStart, equals(0));
      expect(res1.selectionEnd, equals(5));

      const inputOnlyZero = r'Container($0)';
      final res2 = SnippetParser.expand(inputOnlyZero);
      expect(res2.cleanText, equals('Container()'));
      expect(res2.selectionStart, equals(10));
      expect(res2.selectionEnd, equals(10));
    });

    test('choice tabstops (TextMate spec syntax)', () {
      const input = r'${1|one,two,three|}';
      final result = SnippetParser.expand(input);
      expect(result.cleanText, equals('one'));
      expect(result.selectionStart, equals(0));
      expect(result.selectionEnd, equals(3));
    });
  });
}
