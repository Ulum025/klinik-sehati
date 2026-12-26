import 'dart:js_interop';

extension type _WebStorage(JSObject _) implements JSObject {
  external JSString? getItem(JSString key);
  external void setItem(JSString key, JSString value);
  external void removeItem(JSString key);
}

@JS('window.sessionStorage')
external _WebStorage get _sessionStorage;

/// Penyimpanan sesi khusus Web per-tab (`window.sessionStorage`).
/// Memungkinkan Tab 1 login sebagai Pasien dan Tab 2 login sebagai Admin
/// secara bersamaan pada origin yang sama sambil berbagi SQLite lokal yang sama.
Future<String?> readTabSession(String key) async {
  try {
    final val = _sessionStorage.getItem(key.toJS)?.toDart;
    if (val == null || val.isEmpty) return null;
    return val;
  } catch (_) {
    return null;
  }
}

Future<void> writeTabSession(String key, String? value) async {
  try {
    if (value == null || value.isEmpty) {
      _sessionStorage.removeItem(key.toJS);
    } else {
      _sessionStorage.setItem(key.toJS, value.toJS);
    }
  } catch (_) {
    // Abaikan jika sessionStorage dibatasi browser.
  }
}
