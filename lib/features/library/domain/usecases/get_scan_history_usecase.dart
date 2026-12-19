import '../../../../core/models/result.dart';
import '../entities/scan_history_entity.dart';
import '../repos/library_repository.dart';

class GetScanHistoryUseCase {
  final LibraryRepository _libraryRepository;

  const GetScanHistoryUseCase(this._libraryRepository);

  Future<Result<List<ScanHistoryEntity>>> call() {
    return _libraryRepository.getAllScans();
  }
}
