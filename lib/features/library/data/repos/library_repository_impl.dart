import 'package:flutter/foundation.dart';

import '../../../../core/data/parts_metadata_data_source.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/models/errors/app_error_handler.dart';
import '../../../../core/models/result.dart';
import '../../domain/entities/scan_history_entity.dart';
import '../../domain/repos/library_repository.dart';
import '../datasources/library_local_data_source.dart';
import '../datasources/scan_image_storage.dart';
import '../models/scan_history_model.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  final LibraryLocalDataSource _localDataSource;
  final ScanImageStorage _scanImageStorage;
  final PartsMetadataDataSource _partsMetadataDataSource;

  const LibraryRepositoryImpl(
    this._localDataSource,
    this._scanImageStorage,
    this._partsMetadataDataSource,
  );

  @override
  Future<Result<List<ScanHistoryEntity>>> getAllScans() async {
    try {
      final List<ScanHistoryModel> result = await _localDataSource
          .getAllScans();
      final List<ScanHistoryEntity> entities = await Future.wait(
        result.map((scan) async {
          final String resolvedPath = await _scanImageStorage.resolveImagePath(
            scan.imagePath,
          );
          return scan.toEntity(resolvedImagePath: resolvedPath);
        }),
      );
      return Success(List.unmodifiable(entities));
    } catch (e, st) {
      return Failure(AppErrorHandler.handle(e, st));
    }
  }

  @override
  Future<Result<ScanHistoryEntity>> saveScan({
    required String partName,
    required String displayName,
    required String system,
    required double confidence,
    required String sourceImagePath,
  }) async {
    String? savedImagePath;
    try {
      savedImagePath = await _scanImageStorage.persistImage(sourceImagePath);
      final scanModel = ScanHistoryModel(
        partName: partName,
        displayName: displayName,
        system: system,
        confidence: confidence,
        imagePath: savedImagePath,
        scannedAt: DateTime.now(),
      );
      final String resolvedPath = await _scanImageStorage.resolveImagePath(
        savedImagePath,
      );
      final int newId = await _localDataSource.insertScan(scanModel);
      return Success(
        scanModel.toEntity(
          assignedId: newId,
          resolvedImagePath: resolvedPath,
        ),
      );
    } catch (e, st) {
      if (savedImagePath != null) {
        try {
          await _scanImageStorage.deleteImage(savedImagePath);
        } catch (cleanupError) {
          if (kDebugMode) {
            debugPrint(
              'Torc rollback cleanup failed for $savedImagePath: $cleanupError',
            );
          }
        }
      }
      return Failure(AppErrorHandler.handle(e, st));
    }
  }

  @override
  Future<Result<void>> deleteScan(ScanHistoryEntity scan) async {
    try {
      final deletedRows = await _localDataSource.deleteScan(scan.id);
      if (deletedRows > 0) {
        try {
          await _scanImageStorage.deleteImage(scan.imagePath);
        } catch (cleanupError) {
          if (kDebugMode) {
            debugPrint(
              'Torc image cleanup failed for ${scan.imagePath}: $cleanupError',
            );
          }
        }
      }
      return const Success(null);
    } catch (e, st) {
      return Failure(AppErrorHandler.handle(e, st));
    }
  }

  @override
  Future<Result<AnalysisResultEntity>> getScanDetails(
    ScanHistoryEntity scan,
  ) async {
    try {
      final partMetadata = await _partsMetadataDataSource.getPartMetaData(
        scan.partName,
      );
      return Success(
        AnalysisResultEntity(
          partName: scan.partName,
          confidence: scan.confidence,
          imagePath: scan.imagePath,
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
