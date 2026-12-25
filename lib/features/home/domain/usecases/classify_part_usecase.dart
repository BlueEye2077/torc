import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/models/result.dart';
import '../repos/scan_repository.dart';

class ClassifyPartUseCase {
  final ScanRepository _scanRepository;

  const ClassifyPartUseCase(this._scanRepository);

  Future<Result<List<AnalysisResultEntity>>> call(String imagePath) {
    return _scanRepository.analyzeImage(imagePath);
  }
}
