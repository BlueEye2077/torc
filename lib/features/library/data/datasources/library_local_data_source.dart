import 'package:flutter/foundation.dart';

import '../../../../core/database/torc_database.dart';
import '../models/scan_history_model.dart';

class LibraryLocalDataSource {
  final TorcDatabase _torcDatabase;

  const LibraryLocalDataSource(this._torcDatabase);

  Future<int> insertScan(ScanHistoryModel scan) async {
    final db = await _torcDatabase.database;
    return db.insert(ScanHistoryTable.tableName, scan.toInsertMap());
  }

  Future<List<ScanHistoryModel>> getAllScans() async {
    final db = await _torcDatabase.database;
    final result = await db.query(
      ScanHistoryTable.tableName,
      orderBy:
          '${ScanHistoryTable.colScannedAt} DESC, ${ScanHistoryTable.colId} DESC',
    );
    return result.map((e) => ScanHistoryModel.fromMap(e)).toList();
  }

  Future<int> deleteScan(int id) async {
    final db = await _torcDatabase.database;
    return db.delete(
      ScanHistoryTable.tableName,
      where: '${ScanHistoryTable.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllScans() async {
    final db = await _torcDatabase.database;
    final int deletedCount = await db.delete(ScanHistoryTable.tableName);
    if (deletedCount > 0) {
      try {
        await db.execute('VACUUM');
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Torc database VACUUM failed: $e');
        }
      }
    }
    return deletedCount;
  }
}
