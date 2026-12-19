import 'package:image_picker/image_picker.dart';

import '../../../../core/data/parts_metadata_data_source.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/nullable_extensions.dart';
import '../../../../core/models/errors/app_error_handler.dart';
import '../../../../core/models/result.dart';
import '../../domain/repos/scan_repository.dart';
import '../datasources/image_cropper_data_source.dart';
import '../datasources/image_picker_data_source.dart';
import '../datasources/tflite_data_source.dart';

class ScanRepositoryImpl implements ScanRepository {
  final ImagePickerDataSource _imagePickerDataSource;
  final TFLiteDataSource _tfLiteDataSource;
  final PartsMetadataDataSource _partsMetadataDataSource;
  final ImageCropperDataSource _imageCropperDataSource;

  const ScanRepositoryImpl(
    this._imagePickerDataSource,
    this._tfLiteDataSource,
    this._partsMetadataDataSource,
    this._imageCropperDataSource,
  );

  @override
  Future<Result<String?>> pickImage(ImageSource source) async {
    try {
      final imagePath = await _imagePickerDataSource.pickImage(source: source);
      if (imagePath.isNullOrEmpty()) return const Success(null);
      final croppedImagePath = await _imageCropperDataSource.cropImage(
        imagePath!,
      );
      return Success(croppedImagePath);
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
