import 'package:sqflite/sqflite.dart';

import '../../../../core/data/parts_metadata_data_source.dart';
import '../../../../core/database/torc_database.dart';
import '../../../../core/helpers/shared_preference_helper.dart';
import '../../../../core/models/errors/app_exception.dart';
import '../../../../core/models/part_metadata_model.dart';
import '../../../../core/storage/scan_image_storage.dart';

class SystemLocalDataSource {
  final TorcDatabase _torcDatabase;
  final ScanImageStorage _scanImageStorage;
  final PartsMetadataDataSource _partsMetadataDataSource;

  const SystemLocalDataSource(
    this._torcDatabase,
    this._scanImageStorage,
    this._partsMetadataDataSource,
  );

  /// Gets the count of logged scans from the database.
  Future<int> getLoggedScansCount() async {
    final Database db = await _torcDatabase.database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT COUNT(*) FROM ${ScanHistoryTable.tableName}',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// Gets the total storage used by the application, including database and image storage.
  Future<int> getTotalStorageBytes() async {
    final List<int> sizes = await Future.wait([
      _torcDatabase.getDatabaseSizeBytes(),
      _scanImageStorage.getTotalImagesSizeBytes(),
    ]);
    return sizes[0] + sizes[1];
  }

  Future<List<PartMetadataModel>> getAllPartsMetadata() {
    return _partsMetadataDataSource.getAllPartsMetadata();
  }

  bool getAutoSaveScans() => SharedPreferenceHelper.getAutoSaveScans();

  Future<void> setAutoSaveScans(bool enabled) async {
    final bool saved = await SharedPreferenceHelper.setAutoSaveScans(enabled);
    if (!saved) {
      throw const PreferenceSaveException();
    }
  }
}
