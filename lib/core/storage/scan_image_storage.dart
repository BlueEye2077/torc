import '../models/errors/app_exception.dart';
import '../web/torc_web_bridge.dart';

class ScanImageStorage {
  static const String _idbPrefix = 'idb://';
  static int _keySequence = 0;

  Future<String> persistImage(String sourcePath) async {
    final String key =
        'scan_${DateTime.now().microsecondsSinceEpoch}_${_keySequence++}';
    try {
      await TorcWebBridge.persistThumbnail(key, sourcePath);
      return '$_idbPrefix$key';
    } catch (e, st) {
      Error.throwWithStackTrace(StorageException(e), st);
    }
  }

  Future<String> resolveImagePath(String storedKey) async {
    if (!storedKey.startsWith(_idbPrefix)) return storedKey;
    final String key = storedKey.substring(_idbPrefix.length);
    try {
      final String? dataUrl = await TorcWebBridge.getThumbnail(key);
      return dataUrl ?? '';
    } catch (e, st) {
      Error.throwWithStackTrace(StorageAccessException(e), st);
    }
  }

  Future<void> deleteImage(String storedKey) async {
    if (!storedKey.startsWith(_idbPrefix)) return;
    final String key = storedKey.substring(_idbPrefix.length);
    try {
      await TorcWebBridge.deleteThumbnail(key);
    } catch (e, st) {
      Error.throwWithStackTrace(StorageAccessException(e), st);
    }
  }

  Future<int> getTotalImagesSizeBytes() async {
    try {
      return await TorcWebBridge.getThumbnailsTotalBytes();
    } catch (e, st) {
      Error.throwWithStackTrace(StorageAccessException(e), st);
    }
  }

  Future<void> clearAllImages() async {
    try {
      await TorcWebBridge.clearThumbnails();
    } catch (e, st) {
      Error.throwWithStackTrace(StorageAccessException(e), st);
    }
  }
}
