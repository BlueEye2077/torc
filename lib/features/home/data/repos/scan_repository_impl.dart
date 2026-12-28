import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image_picker/image_picker.dart';

import '../../../../core/data/parts_metadata_data_source.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/nullable_extensions.dart';
import '../../../../core/models/errors/app_error_handler.dart';
import '../../../../core/models/errors/app_exception.dart';
import '../../../../core/models/part_metadata_model.dart';
import '../../../../core/models/result.dart';
import '../../../../core/web/torc_web_bridge.dart';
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
  Future<Result<String?>> cropAssetImage(String assetPath) async {
    String? tempBlobUrl;
    try {
      final ByteData assetData = await rootBundle.load(assetPath);
      final Uint8List bytes = assetData.buffer.asUint8List(
        assetData.offsetInBytes,
        assetData.lengthInBytes,
      );
      tempBlobUrl = await TorcWebBridge.createBlobUrl(
        bytes,
        mimeType: 'image/jpeg',
      );
      final String? croppedImagePath = await _imageCropperDataSource.cropImage(
        tempBlobUrl,
      );
      return Success(croppedImagePath);
    } catch (e, st) {
      return Failure(AppErrorHandler.handle(e, st));
    } finally {
      if (tempBlobUrl != null) {
        TorcWebBridge.revokeBlobUrl(tempBlobUrl);
      }
    }
  }

  @override
  Future<Result<List<AnalysisResultEntity>>> analyzeImage(
    String imagePath,
  ) async {
    try {
      final predictions = await _tfLiteDataSource.analyzeImage(imagePath);
      final List<AnalysisResultEntity> results = [];
      for (int i = 0; i < predictions.length; i++) {
        final prediction = predictions[i];
        final PartMetadataModel partMetadata;
        try {
          partMetadata = await _partsMetadataDataSource.getPartMetaData(
            prediction.partName,
          );
        } on MetadataNotFoundException {
          if (i == 0) rethrow;
          if (kDebugMode) {
            debugPrint(
              'Torc: skipping secondary candidate without metadata: ${prediction.partName}',
            );
          }
          continue;
        }
        results.add(
          AnalysisResultEntity(
            partName: prediction.partName,
            confidence: prediction.confidence,
            imagePath: prediction.imagePath,
            displayName: partMetadata.displayName,
            system: partMetadata.system,
            catalogCode: partMetadata.catalogCode,
            searchQuery: partMetadata.searchQuery,
            specs: List.unmodifiable(
              partMetadata.specs.map((e) => e.toEntity()),
            ),
          ),
        );
      }
      return Success(List.unmodifiable(results));
    } catch (e, st) {
      return Failure(AppErrorHandler.handle(e, st));
    }
  }
}
