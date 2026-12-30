import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

class ClipboardService {
  static Future<void> copyToClipboard(BuildContext context, String text,
      {String? message}) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message ?? l10n.commandCopiedToClipboard),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'OK',
            onPressed: () {},
          ),
        ),
      );
    }
  }
}
