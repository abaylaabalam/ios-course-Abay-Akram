import 'package:web/web.dart' as web;

Future<bool> openWhatsApp(Uri uri) async {
  // Open directly during the tap, before any async clipboard or plugin work.
  final tab = web.window.open('about:blank', '_blank');
  if (tab != null) {
    tab.opener = null;
    tab.location.href = uri.toString();
    return true;
  }
  if (web.window.top == web.window) {
    web.window.location.assign(uri.toString());
    return true;
  }
  // The embedded browser can still show a selectable link to copy.
  return false;
}
