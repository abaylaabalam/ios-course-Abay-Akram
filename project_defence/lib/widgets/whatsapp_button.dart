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

  Future<void> open(BuildContext context) async {
    final uri = qumaWhatsApp(text: message);
    if (!kIsWeb) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } catch (_) {
        // Keep the order available even without an external app.
      }
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('WhatsApp'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SelectableText('+7 707 623 57 33'),
              if (message != null) ...[
                const SizedBox(height: 12),
                SelectableText(message!),
              ],
              const SizedBox(height: 12),
              Link(
                uri: uri,
                target: LinkTarget.blank,
                builder: (context, followLink) => FilledButton(
                  onPressed: followLink,
                  child: const Text('WhatsApp ашу'),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => copyQumaText(dialog, message ?? uri.toString(),
                    success: message == null
                        ? 'Сілтеме көшірілді.'
                        : 'Тапсырыс тізімі көшірілді.'),
                child: Text(message == null
                    ? 'Сілтемені көшіру'
                    : 'Тапсырыс тізімін көшіру'),
              ),
              TextButton(
                onPressed: () => copyQumaText(dialog, uri.toString(),
                    success: 'Сілтеме көшірілді.'),
                child: const Text('Чат сілтемесін көшіру'),
              ),
              const Text(
                'Браузер чат ашуға рұқсат бермесе, сілтемені көшіріп аш.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Жабу'),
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
      return TextButton(onPressed: () => open(context), child: text);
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
