import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/models/result.dart';
import '../entities/scan_history_entity.dart';

abstract class LibraryRepository {
  Future<Result<List<ScanHistoryEntity>>> getAllScans();
  Future<Result<ScanHistoryEntity>> saveScan({
    required String partName,
    required String displayName,
    required String system,
    required double confidence,
    required String sourceImagePath,
  });
  Future<Result<void>> deleteScan(ScanHistoryEntity scan);
  Future<Result<void>> clearAllScans();
  Future<Result<AnalysisResultEntity>> getScanDetails(ScanHistoryEntity scan);
}
