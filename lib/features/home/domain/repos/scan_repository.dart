import 'package:image_picker/image_picker.dart';

import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/models/result.dart';

abstract class ScanRepository {
  Future<Result<String?>> pickImage(ImageSource source);
  Future<Result<List<AnalysisResultEntity>>> analyzeImage(String imagePath);
}
