import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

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
  static const String _historyKey = 'torc_web_scan_history_v1';
  static const String _nextIdKey = 'torc_web_next_scan_id_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<Map<String, Object?>>> _readRows(SharedPreferences prefs) async {
    final String? raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return <Map<String, Object?>>[];
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, Object?>>[];
    return decoded
        .whereType<Map>()
        .map((row) => Map<String, Object?>.from(row))
        .toList();
  }

  Future<void> _writeRows(
    SharedPreferences prefs,
    List<Map<String, Object?>> rows,
  ) async {
    final bool saved = await prefs.setString(_historyKey, jsonEncode(rows));
    if (!saved) {
      throw const StorageException('Failed to persist scan history.');
    }
  }

  Future<int> insertScan(Map<String, Object?> row) async {
    final SharedPreferences prefs = await _ensurePrefs();
    final List<Map<String, Object?>> rows = await _readRows(prefs);
    int maxExistingId = 0;
    for (final Map<String, Object?> existing in rows) {
      final int existingId = (existing[ScanHistoryTable.colId] as num?)?.toInt() ?? 0;
      if (existingId > maxExistingId) {
        maxExistingId = existingId;
      }
    }
    final int nextId = math.max(prefs.getInt(_nextIdKey) ?? 0, maxExistingId) + 1;
    // Persist the ID counter before writing the row so a counter failure cannot
    // leave an orphaned row or cause duplicate IDs on subsequent inserts.
    final bool idSaved = await prefs.setInt(_nextIdKey, nextId);
    if (!idSaved) {
      throw const StorageException('Failed to update scan ID sequence.');
    }

    final Map<String, Object?> storedRow = Map<String, Object?>.from(row)
      ..[ScanHistoryTable.colId] = nextId;
    rows.add(storedRow);
    await _writeRows(prefs, rows);
    return nextId;
  }

  Future<List<Map<String, Object?>>> getAllScans() async {
    final SharedPreferences prefs = await _ensurePrefs();
    final List<Map<String, Object?>> rows = await _readRows(prefs);
    rows.sort((a, b) {
      final int timeA = (a[ScanHistoryTable.colScannedAt] as num?)?.toInt() ?? 0;
      final int timeB = (b[ScanHistoryTable.colScannedAt] as num?)?.toInt() ?? 0;
      final int cmp = timeB.compareTo(timeA);
      if (cmp != 0) return cmp;
      final int idA = (a[ScanHistoryTable.colId] as num?)?.toInt() ?? 0;
      final int idB = (b[ScanHistoryTable.colId] as num?)?.toInt() ?? 0;
      return idB.compareTo(idA);
    });
    return rows;
  }

  Future<String?> deleteScanReturningImageKey(int id) async {
    final SharedPreferences prefs = await _ensurePrefs();
    final List<Map<String, Object?>> rows = await _readRows(prefs);
    final int index = rows.indexWhere(
      (row) => (row[ScanHistoryTable.colId] as num?)?.toInt() == id,
    );
    if (index == -1) return null;
    final String? imageKey =
        rows[index][ScanHistoryTable.colImagePath] as String?;
    rows.removeAt(index);
    await _writeRows(prefs, rows);
    return imageKey;
  }

  Future<int> deleteAllScans() async {
    final SharedPreferences prefs = await _ensurePrefs();
    final List<Map<String, Object?>> rows = await _readRows(prefs);
    final int deletedCount = rows.length;
    if (prefs.containsKey(_historyKey)) {
      final bool removed = await prefs.remove(_historyKey);
      if (!removed) {
        throw const StorageException('Failed to clear scan history.');
      }
    }
    return deletedCount;
  }

  Future<int> getLoggedScansCount() async {
    final SharedPreferences prefs = await _ensurePrefs();
    final List<Map<String, Object?>> rows = await _readRows(prefs);
    return rows.length;
  }

  Future<int> getDatabaseSizeBytes() async {
    final SharedPreferences prefs = await _ensurePrefs();
    final String? raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return 0;
    return utf8.encode(raw).length;
  }

  Future<void> closeDatabase() async {
    _prefs = null;
  }
}
