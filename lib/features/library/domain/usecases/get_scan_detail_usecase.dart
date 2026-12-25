import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/models/result.dart';
import '../entities/scan_history_entity.dart';
import '../repos/library_repository.dart';

class GetScanDetailUseCase {
  final LibraryRepository _libraryRepository;

  const GetScanDetailUseCase(this._libraryRepository);

  Future<Result<AnalysisResultEntity>> call(ScanHistoryEntity scan) {
    return _libraryRepository.getScanDetails(scan);
  }
}
