import '../../../../core/models/result.dart';
import '../entities/scan_history_entity.dart';
import '../repos/library_repository.dart';

class SaveScanHistoryUseCase {
  final LibraryRepository _libraryRepository;

  const SaveScanHistoryUseCase(this._libraryRepository);

  Future<Result<ScanHistoryEntity>> call({
    required String partName,
    required String displayName,
    required String system,
    required double confidence,
    required String sourceImagePath,
  }) {
    return _libraryRepository.saveScan(
      partName: partName,
      displayName: displayName,
      system: system,
      confidence: confidence,
      sourceImagePath: sourceImagePath,
    );
  }
}
