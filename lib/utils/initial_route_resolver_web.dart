import 'package:web/web.dart' as web;

String getWebInitialRoute() {
  try {
    final hash = web.window.location.hash.trim();
    if (hash.isNotEmpty) {
      final clean = hash.startsWith('#') ? hash.substring(1) : hash;
      if (clean.isNotEmpty && clean != '/' && clean != '/splash') {
        return clean;
      }
    }
    final path = web.window.location.pathname.trim();
    if (path.isNotEmpty && path != '/' && path != '/splash') {
      return path;
    }
  } catch (_) {}
  return '/splash';
}
