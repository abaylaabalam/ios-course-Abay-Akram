import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'whatsapp_open_native.dart'
    if (dart.library.js_interop) 'whatsapp_open_web.dart' as platform;

Uri qumaWhatsApp({String? text}) =>
    Uri.https('wa.me', '/77076235733', text == null ? null : {'text': text});

String priceQuestion(String product) =>
    'Сәлем! «$product» үлгісінің бағасы қанша?';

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

  Future<void> open(BuildContext context) async {
    final uri = qumaWhatsApp(text: message);
    try {
      if (await platform.openWhatsApp(uri)) return;
    } catch (_) {
      // Show a usable link and order if the host blocks opening the chat.
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('WhatsApp'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Сілтемені көшіріп, Safari не Chrome браузерінде аш.'),
              const SizedBox(height: 8),
              const SelectableText('https://wa.me/77076235733'),
              if (message != null) ...[
                const SizedBox(height: 12),
                SelectableText(message!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Жабу'),
          ),
          TextButton(
            onPressed: () => copyQumaText(dialog, uri.toString(),
                success: 'Сілтеме көшірілді.'),
            child: const Text('Сілтемені көшіру'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text =
        Text(label ?? (message == null ? 'WhatsApp-қа жазу' : 'Тапсырыс беру'));
    if (compact) {
      return TextButton(
        onPressed: () => open(context),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          textStyle: const TextStyle(
              fontSize: 13, decoration: TextDecoration.underline),
        ),
        child: text,
      );
    }
    if (filled) {
      return FilledButton(onPressed: () => open(context), child: text);
    }
    return OutlinedButton(onPressed: () => open(context), child: text);
  }
}

Future<void> copyQumaText(BuildContext context, String text,
    {required String success}) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success)),
    );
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
