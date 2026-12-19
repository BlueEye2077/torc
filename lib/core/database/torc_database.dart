import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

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
