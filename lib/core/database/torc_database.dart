import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/errors/app_exception.dart';

abstract final class ScanHistoryTable {
  static const String tableName = 'scan_history';
  static const String colId = 'id';
  static const String colPartName = 'part_name';
  static const String colDisplayName = 'display_name';
  static const String colSystem = 'system';
  static const String colConfidence = 'confidence';
  static const String colImagePath = 'image_path';
  static const String colScannedAt = 'scanned_at';
}

class TorcDatabase {
  static const String _databaseFileName = 'torc.db';
  static const int _databaseVersion = 1;

  Future<Database>? _torcDatabase;

  Future<Database> get database {
    return _torcDatabase ??= _initDatabase().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _torcDatabase = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<Database> _initDatabase() async {
    final String databasePath = join(
      await getDatabasesPath(),
      _databaseFileName,
    );
    return openDatabase(
      databasePath,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${ScanHistoryTable.tableName} (
        ${ScanHistoryTable.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${ScanHistoryTable.colPartName} TEXT NOT NULL,
        ${ScanHistoryTable.colDisplayName} TEXT NOT NULL,
        ${ScanHistoryTable.colSystem} TEXT NOT NULL,
        ${ScanHistoryTable.colConfidence} REAL NOT NULL,
        ${ScanHistoryTable.colImagePath} TEXT NOT NULL,
        ${ScanHistoryTable.colScannedAt} INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_scan_history_scanned_at
      ON ${ScanHistoryTable.tableName} (
        ${ScanHistoryTable.colScannedAt} DESC,
        ${ScanHistoryTable.colId} DESC
      )
    ''');
  }

  Future<int> getDatabaseSizeBytes() async {
    final String databasePath = join(
      await getDatabasesPath(),
      _databaseFileName,
    );
    // Calculate the total size of the database file and its sidecar files (if any).
    const List<String> sidecarSuffixes = ['', '-wal', '-shm', '-journal'];
    int totalBytes = 0;
    for (final String suffix in sidecarSuffixes) {
      final File file = File('$databasePath$suffix');
      try {
        if (await file.exists()) {
          totalBytes += await file.length();
        }
      } on PathNotFoundException {
        // Sidecar file may be removed by SQLite concurrently.
      } on FileSystemException catch (e, st) {
        Error.throwWithStackTrace(StorageAccessException(e), st);
      }
    }
    return totalBytes;
  }

  Future<void> closeDatabase() async {
    final Future<Database>? future = _torcDatabase;
    if (future == null) return;
    _torcDatabase = null;
    try {
      final Database db = await future;
      if (db.isOpen) await db.close();
    } catch (_) {}
  }
}
