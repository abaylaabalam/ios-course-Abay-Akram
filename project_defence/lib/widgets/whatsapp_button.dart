import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';

Uri qumaWhatsApp({String? text}) =>
    Uri.https('wa.me', '/77076235733', text == null ? null : {'text': text});

String priceQuestion(String product) =>
    'Сәлем! «$product» үлгісінің бағасы қанша?';

void showQumaNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF111111),
        duration: const Duration(milliseconds: 1600),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Color(0xFFFF7758)),
            const SizedBox(width: 10),
            Expanded(
                child:
                    Text(message, style: const TextStyle(color: Colors.white))),
          ],
        ),
      ),
    );
}

class WhatsAppButton extends StatelessWidget {
  const WhatsAppButton({
    super.key,
    this.filled = false,
    this.message,
    this.label,
    this.compact = false,
  });
  final bool filled;
  final String? message;
  final String? label;
  final bool compact;

  Widget orderButton(Widget text, VoidCallback? onPressed) {
    if (compact) return TextButton(onPressed: onPressed, child: text);
    if (filled) return FilledButton(onPressed: onPressed, child: text);
    return OutlinedButton(onPressed: onPressed, child: text);
  }

  @override
  Widget build(BuildContext context) {
    final uri = qumaWhatsApp(text: message);
    final text = Text(label ?? 'WhatsApp ашу');
    if (kIsWeb) {
      return Link(
        uri: uri,
        target: LinkTarget.blank,
        builder: (_, followLink) => orderButton(text, followLink),
      );
    }
    return orderButton(text, () async {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } catch (_) {
        // The copy button in the cart still works without WhatsApp.
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WhatsApp ашылмады. Себеттен тапсырысты көшіріп ал.'),
        ),
      );
    });
  }
}

Future<void> copyQumaText(BuildContext context, String text,
    {required String success}) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showQumaNotice(context, success);
  } catch (_) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Мәтінді қолмен көшір'),
        content: SingleChildScrollView(child: SelectableText(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Жабу'),
          ),
        ],
      ),
    );
  }
}
