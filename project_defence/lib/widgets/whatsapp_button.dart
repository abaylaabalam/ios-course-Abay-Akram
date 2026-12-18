import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class WhatsAppButton extends StatelessWidget {
  const WhatsAppButton({super.key, this.filled = false});
  final bool filled;

  Future<void> open(BuildContext context) async {
    try {
      if (await launchUrl(Uri.https('wa.me', '/message/UUEHK4PMTW7SE1'),
          mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // Keep the link available in a readable fallback message.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('WhatsApp ашылмады: wa.me/message/UUEHK4PMTW7SE1'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    const label = Text('WhatsApp-қа жазу');
    if (filled) {
      return FilledButton(onPressed: () => open(context), child: label);
    }
    return OutlinedButton(onPressed: () => open(context), child: label);
  }
}
