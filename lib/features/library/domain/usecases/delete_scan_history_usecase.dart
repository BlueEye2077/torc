import '../../../../core/models/result.dart';
import '../entities/scan_history_entity.dart';
import '../repos/library_repository.dart';

class DeleteScanHistoryUseCase {
  final LibraryRepository _libraryRepository;

  const DeleteScanHistoryUseCase(this._libraryRepository);

  Future<Result<void>> call(ScanHistoryEntity scan) {
    return _libraryRepository.deleteScan(scan);
  }
}
