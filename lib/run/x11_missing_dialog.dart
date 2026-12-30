import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

class X11MissingDialog extends StatelessWidget {
  const X11MissingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E2E),
      title: Row(
        children: [
          Icon(Icons.warning, color: Colors.orange),
          SizedBox(width: 8),
          Text(l10n.termuxX11Required, style: TextStyle(color: Colors.white)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.termuxCannotShowGraphicalInterfacesBy,
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 16),
          Text(
            l10n.termuxX11IsNotInstalledOn,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel, style: TextStyle(color: Colors.grey)),
        ),
        TextButton.icon(
          onPressed: () async {
            final url =
                Uri.parse('https://github.com/termux/termux-x11/releases');
            if (await canLaunchUrl(url)) {
              await launchUrl(url, mode: LaunchMode.externalApplication);
            }
          },
          icon: const Icon(Icons.download, size: 16),
          label: Text(l10n.download),
          style: TextButton.styleFrom(foregroundColor: Colors.blueAccent),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            // User can try running again manually
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: Text(l10n.installedRetry, style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
