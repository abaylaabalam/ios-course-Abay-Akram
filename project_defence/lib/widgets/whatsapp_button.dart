import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Uri qumaWhatsApp({String? text}) =>
    Uri.https('wa.me', '/77076235733', text == null ? null : {'text': text});

class WhatsAppButton extends StatelessWidget {
  const WhatsAppButton({super.key, this.filled = false, this.message});
  final bool filled;
  final String? message;

  Future<void> open(BuildContext context) async {
    try {
      if (await launchUrl(qumaWhatsApp(text: message),
          mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // Keep the link available in a readable fallback message.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('WhatsApp ашылмады: +7 707 623 57 33'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final label = Text(message == null ? 'WhatsApp-қа жазу' : 'Тапсырыс беру');
    if (filled) {
      return FilledButton(onPressed: () => open(context), child: label);
    }
    return OutlinedButton(onPressed: () => open(context), child: label);
  }
}
