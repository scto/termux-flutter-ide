import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

class FindReplaceBar extends ConsumerStatefulWidget {
  final CodeController controller;
  final VoidCallback onClose;
  final bool initialShowReplace;

  const FindReplaceBar({
    super.key,
    required this.controller,
    required this.onClose,
    this.initialShowReplace = false,
  });

  @override
  ConsumerState<FindReplaceBar> createState() => _FindReplaceBarState();
}

class _FindReplaceBarState extends ConsumerState<FindReplaceBar> {
  final TextEditingController _findController = TextEditingController();
  final TextEditingController _replaceController = TextEditingController();
  final FocusNode _findFocusNode = FocusNode();

  List<Match> _matches = [];
  int _currentMatchIndex = -1;
  late bool _showReplace;
  bool _caseSensitive = false;
  bool _isWholeWord = false;
  bool _isRegex = false;

  @override
  void initState() {
    super.initState();
    _showReplace = widget.initialShowReplace;
    _findFocusNode.requestFocus();
  }

  @override
  void didUpdateWidget(FindReplaceBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialShowReplace != widget.initialShowReplace) {
      setState(() {
        _showReplace = widget.initialShowReplace;
      });
    }
  }

  @override
  void dispose() {
    _findController.dispose();
    _replaceController.dispose();
    _findFocusNode.dispose();
    super.dispose();
  }

  void _search() {
    final query = _findController.text;
    if (query.isEmpty) {
      setState(() {
        _matches = [];
        _currentMatchIndex = -1;
      });
      return;
    }

    RegExp? regExp;
    try {
      final pattern = _isRegex
          ? (_isWholeWord ? r'\b(' + query + r')\b' : query)
          : (_isWholeWord
              ? r'\b' + RegExp.escape(query) + r'\b'
              : RegExp.escape(query));
      regExp = RegExp(pattern, caseSensitive: _caseSensitive);
    } catch (_) {
      setState(() {
        _matches = [];
        _currentMatchIndex = -1;
      });
      return;
    }

    final text = widget.controller.text;
    final matches = regExp.allMatches(text).toList();

    setState(() {
      _matches = matches;
      _currentMatchIndex = matches.isEmpty ? -1 : 0;
    });

    if (matches.isNotEmpty) {
      _goToMatch(_currentMatchIndex);
    }
  }

  void _goToMatch(int index) {
    if (index < 0 || index >= _matches.length) return;

    final match = _matches[index];

    widget.controller.selection = TextSelection(
      baseOffset: match.start,
      extentOffset: match.end,
    );

    setState(() {
      _currentMatchIndex = index;
    });
  }

  void _findNext() {
    if (_matches.isEmpty) return;
    final nextIndex = (_currentMatchIndex + 1) % _matches.length;
    _goToMatch(nextIndex);
  }

  void _findPrevious() {
    if (_matches.isEmpty) return;
    final prevIndex =
        (_currentMatchIndex - 1 + _matches.length) % _matches.length;
    _goToMatch(prevIndex);
  }

  void _replaceCurrent() {
    if (_currentMatchIndex < 0 || _currentMatchIndex >= _matches.length) {
      return;
    }

    final match = _matches[_currentMatchIndex];
    final replacement = _replaceController.text;

    final text = widget.controller.text;
    final newText = text.replaceRange(match.start, match.end, replacement);
    widget.controller.text = newText;

    _search();
  }

  void _replaceAll() {
    final query = _findController.text;
    if (query.isEmpty) return;

    RegExp? regExp;
    try {
      final pattern = _isRegex
          ? (_isWholeWord ? r'\b(' + query + r')\b' : query)
          : (_isWholeWord
              ? r'\b' + RegExp.escape(query) + r'\b'
              : RegExp.escape(query));
      regExp = RegExp(pattern, caseSensitive: _caseSensitive);
    } catch (_) {
      return;
    }

    final replacement = _replaceController.text;
    final text = widget.controller.text;
    final newText = text.replaceAll(regExp, replacement);
    widget.controller.text = newText;

    _search();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: false,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            widget.onClose();
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.enter) {
            if (HardwareKeyboard.instance.isShiftPressed) {
              _findPrevious();
            } else {
              _findNext();
            }
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: Container(
        color: const Color(0xFF1E1E2E),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Find Row
            Row(
              children: [
                // Toggle Replace
                IconButton(
                  icon: Icon(
                    _showReplace ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _showReplace = !_showReplace),
                  tooltip: l10n.toggleReplace,
                ),
                // Find Input
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: TextField(
                      controller: _findController,
                      focusNode: _findFocusNode,
                      decoration: InputDecoration(
                        hintText: l10n.search,
                        hintStyle:
                            const TextStyle(color: Colors.grey, fontSize: 14),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide:
                              const BorderSide(color: Color(0xFF45475A)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF313244),
                      ),
                      style: const TextStyle(fontSize: 14),
                      onChanged: (_) => _search(),
                      onSubmitted: (_) => _findNext(),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Match Count
                if (_matches.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${_currentMatchIndex + 1}/${_matches.length}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                // Previous
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_up, size: 20),
                  onPressed: _findPrevious,
                  tooltip: l10n.previous,
                ),
                // Next
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                  onPressed: _findNext,
                  tooltip: l10n.next,
                ),
                // Case Sensitive Toggle
                _buildToggleButton(
                  label: 'Aa',
                  isSelected: _caseSensitive,
                  tooltip: l10n.matchCase,
                  onTap: () {
                    setState(() => _caseSensitive = !_caseSensitive);
                    _search();
                  },
                ),
                const SizedBox(width: 2),
                // Whole Word Toggle
                _buildToggleButton(
                  label: r'\b',
                  isSelected: _isWholeWord,
                  tooltip: l10n.wholeWord,
                  onTap: () {
                    setState(() => _isWholeWord = !_isWholeWord);
                    _search();
                  },
                ),
                const SizedBox(width: 2),
                // Regex Toggle
                _buildToggleButton(
                  label: '.*',
                  isSelected: _isRegex,
                  tooltip: l10n.regularExpression,
                  onTap: () {
                    setState(() => _isRegex = !_isRegex);
                    _search();
                  },
                ),
                const SizedBox(width: 4),
                // Close
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: widget.onClose,
                  tooltip: l10n.close,
                ),
              ],
            ),
            // Replace Row
            if (_showReplace)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const SizedBox(width: 40), // Align with find input
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: TextField(
                          controller: _replaceController,
                          decoration: InputDecoration(
                            hintText: l10n.replace,
                            hintStyle:
                                const TextStyle(color: Colors.grey, fontSize: 14),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide:
                                  const BorderSide(color: Color(0xFF45475A)),
                            ),
                            filled: true,
                            fillColor: const Color(0xFF313244),
                          ),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    // Replace Single
                    TextButton(
                      onPressed: _replaceCurrent,
                      child: Text(l10n.replace2, style: TextStyle(fontSize: 12)),
                    ),
                    // Replace All
                    TextButton(
                      onPressed: _replaceAll,
                      child: Text(l10n.replaceAll, style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleButton({
    required String label,
    required bool isSelected,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFCBA6F7).withValues(alpha: 0.3)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isSelected ? const Color(0xFFCBA6F7) : Colors.transparent,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? const Color(0xFFCBA6F7) : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}

