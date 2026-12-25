import '../../../../core/entities/analysis_result_entity.dart';

class CatalogPartEntity {
  final String displayName;
  final String system;
  final String catalogCode;
  final List<SpecsEntity> specs;

  const CatalogPartEntity({
    required this.displayName,
    required this.system,
    required this.catalogCode,
    required this.specs,
  });
}
