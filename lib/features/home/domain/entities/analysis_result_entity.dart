class AnalysisResultEntity {
  final String partName;
  final double confidence;
  final String imagePath;
  final String displayName;
  final String system;
  final String catalogCode;
  final String searchQuery;
  final List<SpecsEntity> specs;

  const AnalysisResultEntity({
    required this.partName,
    required this.confidence,
    required this.imagePath,
    required this.displayName,
    required this.system,
    required this.catalogCode,
    required this.searchQuery,
    required this.specs,
  });
}

class SpecsEntity {
  final String label;
  final String value;

  const SpecsEntity({required this.label, required this.value});
}
