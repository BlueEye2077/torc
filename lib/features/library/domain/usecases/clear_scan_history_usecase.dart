import '../../../../core/models/result.dart';
import '../repos/library_repository.dart';

class ClearScanHistoryUseCase {
  final LibraryRepository _libraryRepository;

  const ClearScanHistoryUseCase(this._libraryRepository);

  Future<Result<void>> call() => _libraryRepository.clearAllScans();
}
