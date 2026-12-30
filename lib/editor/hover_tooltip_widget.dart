import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/lsp_service.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

String extractHoverContent(dynamic contents) {
  if (contents == null) return 'No hover information';

  if (contents is String) {
    return contents;
  } else if (contents is Map) {
    return (contents['value'] ?? contents.toString()) as String;
  } else if (contents is List) {
    return contents
        .map((c) {
          if (c is Map) return c['value'] ?? '';
          return c.toString();
        })
        .where((s) => s.isNotEmpty)
        .join('\n\n');
  }
  return contents.toString();
}

class HoverTooltipWidget extends StatelessWidget {
  final String content;
  final VoidCallback? onClose;

  const HoverTooltipWidget({
    super.key,
    required this.content,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400, maxHeight: 300),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF181825),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF45475A)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Color(0xFF89B4FA)),
                  SizedBox(width: 6),
                  Text(
                    l10n.quickInfo,
                    style: TextStyle(
                      color: Color(0xFF89B4FA),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (onClose != null)
                IconButton(
                  icon: const Icon(Icons.close, size: 16, color: Color(0xFFA6ADC8)),
                  onPressed: onClose,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const Divider(color: Color(0xFF313244), height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: SelectableText(
                content,
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 13,
                  color: Color(0xFFCDD6F4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showHoverTooltip(
  BuildContext context,
  WidgetRef ref,
  String filePath,
  int line,
  int column,
) async {
  final lsp = ref.read(lspServiceProvider);
  final hoverData = await lsp.getHover(filePath, line, column);

  if (!context.mounted) return;

  if (hoverData == null || !hoverData.containsKey('contents')) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.noHoverInformationAvailable),
        duration: Duration(seconds: 1),
      ),
    );
    return;
  }

  final rawContents = hoverData['contents'];
  final contentText = extractHoverContent(rawContents);

  showDialog(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: HoverTooltipWidget(
        content: contentText,
        onClose: () => Navigator.of(context).pop(),
      ),
    ),
  );
}
