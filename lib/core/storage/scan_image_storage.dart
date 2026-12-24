import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import '../models/errors/app_exception.dart';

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

  Future<Directory> _getScansDirectoryPathOnly() async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    return Directory(join(appDir.path, 'scans'));
  }

  Future<Directory> _createScansDirectory() async {
    final Directory scansDir = await _getScansDirectoryPathOnly();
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

  Future<int> getTotalImagesSizeBytes() async {
    final Directory scansDir = await _getScansDirectoryPathOnly();
    int totalBytes = 0;
    try {
      if (!await scansDir.exists()) return 0;
      await for (final FileSystemEntity entity in scansDir.list(
        // Prevent following symbolic links to avoid potential infinite loops or unintended directories.
        followLinks: false,
      )) {
        if (entity is File) {
          try {
            totalBytes += await entity.length();
          } on PathNotFoundException {
            // File may have been deleted concurrently.
          }
        }
      }
    } on PathNotFoundException {
      return 0;
    } on FileSystemException catch (e, st) {
      Error.throwWithStackTrace(StorageAccessException(e), st);
    }
    return totalBytes;
  }

  Future<void> clearAllImages() async {
    final Directory scansDir = await _getScansDirectoryPathOnly();
    Object? lastError;
    StackTrace? lastStackTrace;
    try {
      if (!await scansDir.exists()) return;
      await for (final FileSystemEntity entity in scansDir.list(
        followLinks: false,
      )) {
        if (entity is File) {
          try {
            await entity.delete();
          } on PathNotFoundException {
            // File may have been deleted concurrently.
          } catch (e, st) {
            lastError = e;
            lastStackTrace = st;
          }
        }
      }
    } on PathNotFoundException {
      return;
    }
    if (lastError != null && lastStackTrace != null) {
      Error.throwWithStackTrace(lastError, lastStackTrace);
    }
  }
}
