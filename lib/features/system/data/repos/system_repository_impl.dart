import '../../../../core/models/errors/app_error_handler.dart';
import '../../../../core/models/result.dart';
import '../../domain/entities/catalog_part_entity.dart';
import '../../domain/entities/system_info_entity.dart';
import '../../domain/repos/system_repository.dart';
import '../datasources/system_local_data_source.dart';

class SystemRepositoryImpl implements SystemRepository {
  final SystemLocalDataSource _localDataSource;

  const SystemRepositoryImpl(this._localDataSource);

  @override
  Future<Result<SystemInfoEntity>> getSystemInfo() async {
    try {
      final (loggedScansCount, storageBytes, partsMetadata) = await (
        _localDataSource.getLoggedScansCount(),
        _localDataSource.getTotalStorageBytes(),
        _localDataSource.getAllPartsMetadata(),
      ).wait;

      final List<CatalogPartEntity> catalogParts = List.unmodifiable(
        partsMetadata.map(
          (part) => CatalogPartEntity(
            displayName: part.displayName,
            system: part.system,
            catalogCode: part.catalogCode,
            specs: List.unmodifiable(part.specs.map((spec) => spec.toEntity())),
          ),
        ),
      );
      final int supportedSystemsCount = catalogParts
          .map((part) => part.system)
          .toSet()
          .length;

      return Success(
        SystemInfoEntity(
          supportedPartsCount: catalogParts.length,
          supportedSystemsCount: supportedSystemsCount,
          loggedScansCount: loggedScansCount,
          storageBytes: storageBytes,
          autoSaveScans: _localDataSource.getAutoSaveScans(),
          catalogParts: catalogParts,
        ),
      );
    } catch (e, st) {
      return Failure(AppErrorHandler.handle(e, st));
    }
  }

  @override
  Future<Result<bool>> setAutoSaveScans(bool enabled) async {
    try {
      await _localDataSource.setAutoSaveScans(enabled);
      return Success(enabled);
    } catch (e, st) {
      return Failure(AppErrorHandler.handle(e, st));
    }
  }
}
