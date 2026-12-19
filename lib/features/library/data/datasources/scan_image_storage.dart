import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/models/errors/app_exception.dart';

class ScanImageStorage {
  Future<Directory>? _scanDirFuture;
  static const Set<String> _allowedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
  };

  Future<String> persistImage(String sourcePath) async {
    final String ext = extension(sourcePath).toLowerCase();
    final String safeExt = _allowedExtensions.contains(ext) ? ext : '.jpg';
    final String uniqueFileName =
        'scan_${DateTime.now().microsecondsSinceEpoch}$safeExt';
    try {
      final String resolvedPath = await resolveImagePath(uniqueFileName);
      await File(sourcePath).copy(resolvedPath);
      return uniqueFileName;
    } on FileSystemException catch (e) {
      throw StorageException(e);
    }
  }

  Future<Directory> _getScansDirectory() {
    return _scanDirFuture ??= _createScansDirectory().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _scanDirFuture = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<Directory> _createScansDirectory() async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final Directory scansDir = Directory(join(appDir.path, 'scans'));
    await scansDir.create(recursive: true);
    return scansDir;
  }

  Future<String> resolveImagePath(String fileName) async {
    final Directory scansDir = await _getScansDirectory();
    return join(scansDir.path, basename(fileName));
  }

  Future<void> deleteImage(String fileNameOrPath) async {
    final String path = await resolveImagePath(fileNameOrPath);
    try {
      await File(path).delete();
    } on PathNotFoundException catch (_) {
      // If the file doesn't exist, we can ignore the error.
    }
  }
}
