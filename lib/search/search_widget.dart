import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers.dart';
import '../theme/app_theme.dart';
import 'search_providers.dart';
import '../editor/editor_request_provider.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

class SearchWidget extends ConsumerStatefulWidget {
  const SearchWidget({super.key});

  @override
  ConsumerState<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends ConsumerState<SearchWidget> {
  final _controller = TextEditingController();
  final _includeController = TextEditingController();
  final _excludeController = TextEditingController();
  final _focusNode = FocusNode();

  final Set<String> _collapsedFiles = {};
  bool _showFilter = false;

  @override
  void dispose() {
    _controller.dispose();
    _includeController.dispose();
    _excludeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchResultsProvider);
    final options = ref.watch(searchOptionsProvider);

    return Container(
      color: AppTheme.surface,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  size: 16,
                  color: AppTheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.search3,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    _showFilter ? Icons.filter_alt : Icons.filter_alt_outlined,
                    size: 16,
                    color: _showFilter ? AppTheme.secondary : Colors.grey,
                  ),
                  onPressed: () => setState(() => _showFilter = !_showFilter),
                  tooltip: l10n.includeExcludeFilter,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Search Input & Options Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: l10n.searchInFiles,
                          prefixIcon: const Icon(Icons.search, size: 18),
                          suffixIcon: _controller.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _controller.clear();
                                    ref
                                        .read(searchQueryProvider.notifier)
                                        .setQuery('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppTheme.surfaceVariant,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          isDense: true,
                        ),
                        onChanged: (value) {
                          Future.delayed(const Duration(milliseconds: 300), () {
                            if (_controller.text == value) {
                              ref
                                  .read(searchQueryProvider.notifier)
                                  .setQuery(value);
                            }
                          });
                        },
                        onSubmitted: (value) {
                          ref
                              .read(searchQueryProvider.notifier)
                              .setQuery(value);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Option Toggles Row
                Row(
                  children: [
                    _buildOptionButton(
                      label: 'Aa',
                      isSelected: options.isCaseSensitive,
                      tooltip: l10n.matchCaseCaseSensitive,
                      onTap: () => ref
                          .read(searchOptionsProvider.notifier)
                          .toggleCaseSensitive(),
                    ),
                    const SizedBox(width: 4),
                    _buildOptionButton(
                      label: r'\b',
                      isSelected: options.isWholeWord,
                      tooltip: l10n.matchWholeWord,
                      onTap: () => ref
                          .read(searchOptionsProvider.notifier)
                          .toggleWholeWord(),
                    ),
                    const SizedBox(width: 4),
                    _buildOptionButton(
                      label: '.*',
                      isSelected: options.isRegex,
                      tooltip: l10n.useRegularExpression,
                      onTap: () => ref
                          .read(searchOptionsProvider.notifier)
                          .toggleRegex(),
                    ),
                  ],
                ),

                // Expandable Include / Exclude Filters
                if (_showFilter) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 32,
                    child: TextField(
                      controller: _includeController,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: l10n.filesToIncludeEGDart,
                        hintStyle: const TextStyle(fontSize: 11),
                        filled: true,
                        fillColor: AppTheme.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        isDense: true,
                      ),
                      onChanged: (val) => ref
                          .read(searchOptionsProvider.notifier)
                          .setIncludePattern(val),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 32,
                    child: TextField(
                      controller: _excludeController,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: l10n.filesToExcludeEGG,
                        hintStyle: const TextStyle(fontSize: 11),
                        filled: true,
                        fillColor: AppTheme.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        isDense: true,
                      ),
                      onChanged: (val) => ref
                          .read(searchOptionsProvider.notifier)
                          .setExcludePattern(val),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Results
          Expanded(
            child: resultsAsync.when(
              data: (results) => _buildResults(results),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l10n.error(e))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton({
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
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.secondary.withValues(alpha: 0.3)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isSelected ? AppTheme.secondary : Colors.grey.shade700,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isSelected ? AppTheme.secondary : AppTheme.textDisabled,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(List<SearchResult> results) {
    final query = ref.watch(searchQueryProvider);
    if (query.isEmpty) {
      return Center(
        child: Text(
          l10n.typeToSearchInFiles,
          style: TextStyle(color: AppTheme.textDisabled),
        ),
      );
    }

    if (results.isEmpty) {
      return Center(
        child: Text(
          l10n.noResultsFound,
          style: TextStyle(color: AppTheme.textDisabled),
        ),
      );
    }

    // Group by file
    final groupedResults = <String, List<SearchResult>>{};
    for (final result in results) {
      groupedResults.putIfAbsent(result.filePath, () => []).add(result);
    }

    return ListView.builder(
      itemCount: groupedResults.length,
      itemBuilder: (context, index) {
        final filePath = groupedResults.keys.elementAt(index);
        final fileResults = groupedResults[filePath]!;

        return _buildFileResultGroup(filePath, fileResults);
      },
    );
  }

  Widget _buildFileResultGroup(String filePath, List<SearchResult> results) {
    final fileName = filePath.split('/').last;
    final isCollapsed = _collapsedFiles.contains(filePath);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // File header (collapsible)
        InkWell(
          onTap: () {
            setState(() {
              if (isCollapsed) {
                _collapsedFiles.remove(filePath);
              } else {
                _collapsedFiles.add(filePath);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Icon(
                  isCollapsed
                      ? Icons.keyboard_arrow_right
                      : Icons.keyboard_arrow_down,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Icon(
                  _getFileIcon(fileName),
                  size: 14,
                  color: _getFileColor(fileName),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    fileName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${results.length}',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Results list (if not collapsed)
        if (!isCollapsed)
          ...results.map((result) => _buildResultItem(result)),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildResultItem(SearchResult result) {
    return InkWell(
      onTap: () => _openResult(result),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Line and Column badge
            SizedBox(
              width: 65,
              child: Text(
                'L${result.lineNumber}, C${result.column}',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
            // Line content with highlighted match
            Expanded(
              child: _buildHighlightedText(result),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightedText(SearchResult result) {
    final text = result.lineContent;
    int matchIndex = result.column - 1;
    int matchLength = result.matchLength;

    if (matchIndex < 0 || matchIndex >= text.length) {
      final lowerText = text.toLowerCase();
      final lowerMatch = result.matchText.toLowerCase();
      matchIndex = lowerText.indexOf(lowerMatch);
      matchLength = result.matchText.length;
    }

    if (matchIndex == -1 || matchLength <= 0 || matchIndex + matchLength > text.length) {
      return Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.white70),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: const TextStyle(fontSize: 12, color: Colors.white),
        children: [
          TextSpan(text: text.substring(0, matchIndex)),
          TextSpan(
            text: text.substring(matchIndex, matchIndex + matchLength),
            style: const TextStyle(
              backgroundColor: Color(0xFFF9E2AF),
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: text.substring(matchIndex + matchLength)),
        ],
      ),
    );
  }

  void _openResult(SearchResult result) {
    ref.read(openFilesProvider.notifier).add(result.filePath);
    ref.read(currentFileProvider.notifier).select(result.filePath);

    Future.delayed(const Duration(milliseconds: 100), () {
      ref.read(editorRequestProvider.notifier).jumpToLine(
            result.filePath,
            result.lineNumber,
            result.column,
          );
    });
  }

  IconData _getFileIcon(String name) {
    if (name.endsWith('.dart')) return Icons.flutter_dash;
    if (name.endsWith('.yaml')) return Icons.settings;
    if (name.endsWith('.md')) return Icons.description;
    return Icons.insert_drive_file;
  }

  Color _getFileColor(String name) {
    if (name.endsWith('.dart')) return const Color(0xFF89B4FA);
    if (name.endsWith('.yaml')) return const Color(0xFFF9E2AF);
    if (name.endsWith('.md')) return const Color(0xFFA6E3A1);
    return Colors.grey;
  }
}

