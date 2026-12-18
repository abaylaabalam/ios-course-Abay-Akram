import 'package:url_launcher/url_launcher.dart';

Future<bool> openWhatsApp(Uri uri) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return true;
  } catch (_) {
    // Try the device's default handler below.
  }
  return launchUrl(uri);
}
