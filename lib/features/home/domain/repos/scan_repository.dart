import 'package:image_picker/image_picker.dart';
import 'package:torc/core/models/result.dart';
import 'package:torc/features/home/domain/entities/analysis_result_entity.dart';

abstract class ScanRepository {
  Future<Result<String?>> pickImage(ImageSource source);
  Future<Result<AnalysisResultEntity>> analyzeImage(String imagePath);
}
