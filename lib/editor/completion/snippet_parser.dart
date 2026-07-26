class SnippetExpansion {
  final String cleanText;
  final int selectionStart;
  final int selectionEnd;

  const SnippetExpansion({
    required this.cleanText,
    required this.selectionStart,
    required this.selectionEnd,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SnippetExpansion &&
          runtimeType == other.runtimeType &&
          cleanText == other.cleanText &&
          selectionStart == other.selectionStart &&
          selectionEnd == other.selectionEnd;

  @override
  int get hashCode =>
      cleanText.hashCode ^ selectionStart.hashCode ^ selectionEnd.hashCode;

  @override
  String toString() =>
      'SnippetExpansion(cleanText: $cleanText, selectionStart: $selectionStart, selectionEnd: $selectionEnd)';
}

abstract class _SnippetNode {}

class _LiteralNode extends _SnippetNode {
  final String text;
  _LiteralNode(this.text);
}

class _PlaceholderNode extends _SnippetNode {
  final int index;
  final List<_SnippetNode> children;
  final List<String>? choices;

  _PlaceholderNode({
    required this.index,
    required this.children,
    this.choices,
  });
}

class _ParseResult {
  final _PlaceholderNode node;
  final int nextIndex;

  _ParseResult(this.node, this.nextIndex);
}

class SnippetParser {
  static SnippetExpansion expand(String rawSnippet) {
    if (rawSnippet.isEmpty) {
      return const SnippetExpansion(
        cleanText: '',
        selectionStart: 0,
        selectionEnd: 0,
      );
    }

    final nodes = _parseNodes(rawSnippet);

    final Map<int, String> indexDefaults = {};
    _collectDefaults(nodes, indexDefaults);

    final Set<int> indices = {};
    _collectIndices(nodes, indices);

    int? targetIndex;
    final positiveIndices = indices.where((i) => i > 0).toList()..sort();
    if (positiveIndices.isNotEmpty) {
      targetIndex = positiveIndices.first;
    } else if (indices.contains(0)) {
      targetIndex = 0;
    }

    final StringBuffer cleanBuffer = StringBuffer();
    int? selStart;
    int? selEnd;

    _renderNodes(
      nodes: nodes,
      indexDefaults: indexDefaults,
      buffer: cleanBuffer,
      targetIndex: targetIndex,
      onTargetFound: (start, end) {
        if (selStart == null) {
          selStart = start;
          selEnd = end;
        }
      },
    );

    final cleanText = cleanBuffer.toString();
    final finalSelStart = selStart ?? cleanText.length;
    final finalSelEnd = selEnd ?? cleanText.length;

    return SnippetExpansion(
      cleanText: cleanText,
      selectionStart: finalSelStart,
      selectionEnd: finalSelEnd,
    );
  }

  static List<_SnippetNode> _parseNodes(String input) {
    int i = 0;
    final List<_SnippetNode> nodes = [];
    final StringBuffer literalBuf = StringBuffer();

    void flushLiteral() {
      if (literalBuf.isNotEmpty) {
        nodes.add(_LiteralNode(literalBuf.toString()));
        literalBuf.clear();
      }
    }

    while (i < input.length) {
      if (input[i] == '\\' && i + 1 < input.length) {
        final next = input[i + 1];
        if (next == r'$' || next == r'}' || next == r'\' || next == r'|' || next == r',') {
          literalBuf.write(next);
          i += 2;
          continue;
        } else {
          literalBuf.write(input[i]);
          i++;
          continue;
        }
      }

      if (input[i] == r'$') {
        final pResult = _tryParsePlaceholder(input, i);
        if (pResult != null) {
          flushLiteral();
          nodes.add(pResult.node);
          i = pResult.nextIndex;
          continue;
        }
      }

      literalBuf.write(input[i]);
      i++;
    }

    flushLiteral();
    return nodes;
  }

  static _ParseResult? _tryParsePlaceholder(String input, int start) {
    if (start + 1 < input.length && input[start + 1] == '{') {
      final match = RegExp(r'^\$\{([0-9]+)').firstMatch(input.substring(start));
      if (match != null) {
        final index = int.parse(match.group(1)!);
        int p = start + match.end;

        if (p < input.length) {
          if (input[p] == '}') {
            return _ParseResult(_PlaceholderNode(index: index, children: []), p + 1);
          } else if (input[p] == ':') {
            p++;
            int depth = 1;
            int bodyStart = p;
            int bodyEnd = -1;

            while (p < input.length && depth > 0) {
              if (input[p] == '\\' && p + 1 < input.length) {
                p += 2;
              } else if (input[p] == '{') {
                depth++;
                p++;
              } else if (input[p] == '}') {
                depth--;
                if (depth == 0) {
                  bodyEnd = p;
                }
                p++;
              } else {
                p++;
              }
            }

            if (bodyEnd != -1) {
              final bodyStr = input.substring(bodyStart, bodyEnd);
              final children = _parseNodes(bodyStr);
              return _ParseResult(_PlaceholderNode(index: index, children: children), p);
            }
          } else if (input[p] == '|') {
            p++;
            int choiceStart = p;
            int choiceEnd = -1;

            while (p < input.length) {
              if (input[p] == '\\' && p + 1 < input.length) {
                p += 2;
              } else if (input.substring(p).startsWith('|}')) {
                choiceEnd = p;
                p += 2;
                break;
              } else {
                p++;
              }
            }

            if (choiceEnd != -1) {
              final choicesStr = input.substring(choiceStart, choiceEnd);
              final choices = _splitChoices(choicesStr);
              return _ParseResult(_PlaceholderNode(index: index, children: [], choices: choices), p);
            }
          }
        }
      }
    }

    final simpleMatch = RegExp(r'^\$([0-9]+)').firstMatch(input.substring(start));
    if (simpleMatch != null) {
      final index = int.parse(simpleMatch.group(1)!);
      return _ParseResult(_PlaceholderNode(index: index, children: []), start + simpleMatch.end);
    }

    return null;
  }

  static List<String> _splitChoices(String choicesStr) {
    final List<String> result = [];
    final StringBuffer buf = StringBuffer();
    int i = 0;
    while (i < choicesStr.length) {
      if (choicesStr[i] == '\\' && i + 1 < choicesStr.length) {
        buf.write(choicesStr[i + 1]);
        i += 2;
      } else if (choicesStr[i] == ',') {
        result.add(buf.toString());
        buf.clear();
        i++;
      } else {
        buf.write(choicesStr[i]);
        i++;
      }
    }
    result.add(buf.toString());
    return result;
  }

  static void _collectIndices(List<_SnippetNode> nodes, Set<int> indices) {
    for (final node in nodes) {
      if (node is _PlaceholderNode) {
        indices.add(node.index);
        _collectIndices(node.children, indices);
      }
    }
  }

  static void _collectDefaults(List<_SnippetNode> nodes, Map<int, String> defaults) {
    for (final node in nodes) {
      if (node is _PlaceholderNode) {
        if (!defaults.containsKey(node.index)) {
          if (node.choices != null && node.choices!.isNotEmpty) {
            defaults[node.index] = node.choices!.first;
          } else if (node.children.isNotEmpty) {
            _collectDefaults(node.children, defaults);
            final StringBuffer buf = StringBuffer();
            for (final child in node.children) {
              if (child is _LiteralNode) {
                buf.write(child.text);
              } else if (child is _PlaceholderNode) {
                buf.write(defaults[child.index] ?? '');
              }
            }
            defaults[node.index] = buf.toString();
          } else {
            defaults[node.index] = '';
          }
        } else {
          _collectDefaults(node.children, defaults);
        }
      }
    }
  }

  static void _renderNodes({
    required List<_SnippetNode> nodes,
    required Map<int, String> indexDefaults,
    required StringBuffer buffer,
    required int? targetIndex,
    required Function(int start, int end) onTargetFound,
  }) {
    for (final node in nodes) {
      if (node is _LiteralNode) {
        buffer.write(node.text);
      } else if (node is _PlaceholderNode) {
        final textToRender = indexDefaults[node.index] ?? '';
        final isTarget = targetIndex != null && node.index == targetIndex;

        if (isTarget) {
          final start = buffer.length;
          buffer.write(textToRender);
          final end = buffer.length;
          onTargetFound(start, end);
        } else {
          buffer.write(textToRender);
        }
      }
    }
  }
}
