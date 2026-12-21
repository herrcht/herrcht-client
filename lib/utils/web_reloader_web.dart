import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

void reloadWebPage() {
  unawaited(_purgeCachesAndReload());
}

Future<void> _purgeCachesAndReload() async {
  try {
    // 1. Limpa Cache Storage (flutter-app-manifest, flutter-temp-cache, etc.)
    final cacheStorage = web.window.caches;
    final keys = (await cacheStorage.keys().toDart).toDart;
    for (final key in keys) {
      await cacheStorage.delete(key.toDart).toDart;
    }
  } catch (_) {
    // Ignora caso Cache API esteja bloqueada (ex.: contexto privado/iframe).
  }

  try {
    // 2. Desregistra Service Workers para evitar servir bundle antigo no reload
    final swContainer = web.window.navigator.serviceWorker;
    final registrations = (await swContainer.getRegistrations().toDart).toDart;
    for (final reg in registrations) {
      await reg.unregister().toDart;
    }
  } catch (_) {
    // Ignora se Service Worker não estiver disponível.
  }

  // 3. Força bypass de cache HTTP no index.html preservando path e hash
  final current = Uri.parse(web.window.location.href);
  final nextParams = Map<String, String>.from(current.queryParameters)
    ..['_r'] = DateTime.now().millisecondsSinceEpoch.toString();

  final freshUri = current.replace(queryParameters: nextParams);
  web.window.location.replace(freshUri.toString());
}