import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

@JS('window')
external JSObject get _window;

@JS('TorcWeb')
external JSObject? get _torcWeb;

@JS('removeSplashFromWeb')
external JSFunction? get _removeSplashFn;

extension type _TorcWebRuntime._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> initModel(JSUint8Array modelBytes);
  external JSPromise<JSFloat32Array> classifyImage(JSString imageUrl);
  external JSString createBlobUrl(JSUint8Array bytes, JSString mimeType);
  external void revokeBlobUrl(JSString url);
  external JSPromise<JSNumber> persistThumbnail(
    JSString key,
    JSString imageUrl,
  );
  external JSPromise<JSString?> getThumbnail(JSString key);
  external JSPromise<JSAny?> deleteThumbnail(JSString key);
  external JSPromise<JSAny?> clearThumbnails();
  external JSPromise<JSNumber> getThumbnailsTotalBytes();
}

class TorcWebBridge {
  TorcWebBridge._();

  static const int _maxWaitAttempts = 100;
  static const Duration _pollInterval = Duration(milliseconds: 50);

  static Future<_TorcWebRuntime> _ensureRuntime() async {
    for (int i = 0; i < _maxWaitAttempts; i++) {
      final JSObject? runtime = _torcWeb;
      if (runtime != null) {
        return _TorcWebRuntime._(runtime);
      }
      await Future<void>.delayed(_pollInterval);
    }
    throw StateError('TorcWeb JS runtime failed to load.');
  }

  static Future<void> initModel(Uint8List modelBytes) async {
    final _TorcWebRuntime runtime = await _ensureRuntime();
    await runtime.initModel(modelBytes.toJS).toDart;
  }

  static Future<List<double>> classifyImage(String imageUrl) async {
    final _TorcWebRuntime runtime = await _ensureRuntime();
    final JSFloat32Array output = await runtime
        .classifyImage(imageUrl.toJS)
        .toDart;
    return output.toDart.toList(growable: false);
  }

  static Future<String> createBlobUrl(
    Uint8List bytes, {
    String mimeType = 'image/jpeg',
  }) async {
    final _TorcWebRuntime runtime = await _ensureRuntime();
    return runtime.createBlobUrl(bytes.toJS, mimeType.toJS).toDart;
  }

  static void revokeBlobUrl(String url) {
    final JSObject? runtime = _torcWeb;
    if (runtime == null) return;
    _TorcWebRuntime._(runtime).revokeBlobUrl(url.toJS);
  }

  static Future<void> persistThumbnail(String key, String imageUrl) async {
    final _TorcWebRuntime runtime = await _ensureRuntime();
    await runtime.persistThumbnail(key.toJS, imageUrl.toJS).toDart;
  }

  static Future<String?> getThumbnail(String key) async {
    final _TorcWebRuntime runtime = await _ensureRuntime();
    final JSString? value = await runtime.getThumbnail(key.toJS).toDart;
    return value?.toDart;
  }

  static Future<void> deleteThumbnail(String key) async {
    final _TorcWebRuntime runtime = await _ensureRuntime();
    await runtime.deleteThumbnail(key.toJS).toDart;
  }

  static Future<void> clearThumbnails() async {
    final _TorcWebRuntime runtime = await _ensureRuntime();
    await runtime.clearThumbnails().toDart;
  }

  static Future<int> getThumbnailsTotalBytes() async {
    final _TorcWebRuntime runtime = await _ensureRuntime();
    final JSNumber value = await runtime.getThumbnailsTotalBytes().toDart;
    return value.toDartInt;
  }

  static void removeSplashFromWeb() {
    _removeSplashFn?.callAsFunction();
  }

  static void registerBackHandler(bool Function() onBack) {
    _window.setProperty('__torcOnBack'.toJS, onBack.toJS);
  }
}
