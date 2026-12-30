import 'dart:js_interop';

@JS('window.localStorage')
external _LocalStorage? get _localStorage;

extension type _LocalStorage(JSObject _) implements JSObject {
  external JSString? getItem(JSString key);
  external void setItem(JSString key, JSString value);
  external void removeItem(JSString key);
}

String? readStoredToken(String key) {
  try {
    return _localStorage?.getItem(key.toJS)?.toDart;
  } catch (_) {
    return null;
  }
}

void writeStoredToken(String key, String token) {
  try {
    _localStorage?.setItem(key.toJS, token.toJS);
  } catch (_) {
    // Ignore storage quota/privacy-mode errors; in-memory session still works.
  }
}

void clearStoredToken(String key) {
  try {
    _localStorage?.removeItem(key.toJS);
  } catch (_) {
    // Ignore storage errors.
  }
}
