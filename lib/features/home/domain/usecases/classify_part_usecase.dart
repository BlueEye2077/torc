import 'package:torc/core/models/result.dart';
import 'package:torc/features/home/domain/entities/analysis_result_entity.dart';
import 'package:torc/features/home/domain/repos/scan_repository.dart';

class ClassifyPartUseCase {
  final ScanRepository _scanRepository;

  const ClassifyPartUseCase(this._scanRepository);

  Future<Result<AnalysisResultEntity>> call(String imagePath) {
    return _scanRepository.analyzeImage(imagePath);
  }
}
