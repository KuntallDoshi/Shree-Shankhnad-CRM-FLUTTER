import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('Blob')
extension type _JsBlob._(JSObject _) implements JSObject {
  external factory _JsBlob(JSArray<JSAny> parts, _JsBlobOptions options);
}

extension type _JsBlobOptions._(JSObject _) implements JSObject {
  external factory _JsBlobOptions({JSString type});
}

@JS('URL.createObjectURL')
external JSString _createObjectUrl(_JsBlob blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(JSString url);

@JS('window.open')
external JSObject? _windowOpen(JSString url, JSString target);

bool openPdfBytesForPrint(Uint8List bytes) {
  try {
    final blob = _JsBlob(
      [bytes.toJS].toJS,
      _JsBlobOptions(type: 'application/pdf'.toJS),
    );
    final url = _createObjectUrl(blob);
    final opened = _windowOpen(url, '_blank'.toJS);
    unawaited(
      Future<void>.delayed(const Duration(seconds: 60), () {
        try {
          _revokeObjectUrl(url);
        } catch (_) {}
      }),
    );
    return opened != null;
  } catch (_) {
    return false;
  }
}
