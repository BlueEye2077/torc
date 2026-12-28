import '../../../../core/database/torc_database.dart';
import '../models/scan_history_model.dart';

class LibraryLocalDataSource {
  final TorcDatabase _torcDatabase;

  const LibraryLocalDataSource(this._torcDatabase);

  Future<int> insertScan(ScanHistoryModel scan) {
    return _torcDatabase.insertScan(scan.toInsertMap());
  }

  Future<List<ScanHistoryModel>> getAllScans() async {
    final List<Map<String, Object?>> result = await _torcDatabase.getAllScans();
    return result.map((e) => ScanHistoryModel.fromMap(e)).toList();
  }

  Future<String?> deleteScanReturningImageKey(int id) {
    return _torcDatabase.deleteScanReturningImageKey(id);
  }

  Future<int> deleteAllScans() {
    return _torcDatabase.deleteAllScans();
  }
}
