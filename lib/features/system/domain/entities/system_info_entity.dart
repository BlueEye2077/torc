import 'catalog_part_entity.dart';

class SystemInfoEntity {
  final int supportedPartsCount;
  final int supportedSystemsCount;
  final int loggedScansCount;
  final int storageBytes;
  final bool autoSaveScans;
  final List<CatalogPartEntity> catalogParts;

  const SystemInfoEntity({
    required this.supportedPartsCount,
    required this.supportedSystemsCount,
    required this.loggedScansCount,
    required this.storageBytes,
    required this.autoSaveScans,
    required this.catalogParts,
  });

  SystemInfoEntity copyWith({
    int? supportedPartsCount,
    int? supportedSystemsCount,
    int? loggedScansCount,
    int? storageBytes,
    bool? autoSaveScans,
    List<CatalogPartEntity>? catalogParts,
  }) {
    return SystemInfoEntity(
      supportedPartsCount: supportedPartsCount ?? this.supportedPartsCount,
      supportedSystemsCount:
          supportedSystemsCount ?? this.supportedSystemsCount,
      loggedScansCount: loggedScansCount ?? this.loggedScansCount,
      storageBytes: storageBytes ?? this.storageBytes,
      autoSaveScans: autoSaveScans ?? this.autoSaveScans,
      catalogParts: catalogParts ?? this.catalogParts,
    );
  }
}
