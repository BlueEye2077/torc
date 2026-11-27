import 'package:image_picker/image_picker.dart';
import 'package:torc/core/models/errors/app_error_handler.dart';
import 'package:torc/core/models/result.dart';
import 'package:torc/features/home/data/datasources/image_picker_data_source.dart';
import 'package:torc/features/home/data/datasources/parts_metadata_data_source.dart';
import 'package:torc/features/home/data/datasources/tflite_data_source.dart';
import 'package:torc/features/home/domain/entities/analysis_result_entity.dart';
import 'package:torc/features/home/domain/repos/scan_repository.dart';

class ScanRepositoryImpl implements ScanRepository {
  final ImagePickerDataSource _imagePickerDataSource;
  final TFLiteDataSource _tfLiteDataSource;
  final PartsMetadataDataSource _partsMetadataDataSource;

  const ScanRepositoryImpl(
    this._imagePickerDataSource,
    this._tfLiteDataSource,
    this._partsMetadataDataSource,
  );

  @override
  Future<Result<String?>> pickImage(ImageSource source) async {
    try {
      final path = await _imagePickerDataSource.pickImage(source: source);
      return Success(path);
    } catch (e, st) {
      return Failure(AppErrorHandler.handle(e, st));
    }
  }

  @override
  Future<Result<AnalysisResultEntity>> analyzeImage(String imagePath) async {
    try {
      final analyzeResult = await _tfLiteDataSource.analyzeImage(imagePath);
      final partMetadata = await _partsMetadataDataSource.getPartMetaData(
        analyzeResult.partName,
      );
      return Success(
        AnalysisResultEntity(
          partName: analyzeResult.partName,
          confidence: analyzeResult.confidence,
          imagePath: analyzeResult.imagePath,
          displayName: partMetadata.displayName,
          system: partMetadata.system,
          catalogCode: partMetadata.catalogCode,
          searchQuery: partMetadata.searchQuery,
          specs: List.unmodifiable(partMetadata.specs.map((e) => e.toEntity())),
        ),
      );
    } catch (e, st) {
      return Failure(AppErrorHandler.handle(e, st));
    }
  }
}
