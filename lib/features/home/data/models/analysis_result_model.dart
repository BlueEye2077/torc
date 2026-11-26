class AnalysisResultModel {
  final String partName;
  final double confidence;
  final String imagePath;

  const AnalysisResultModel({
    required this.partName,
    required this.confidence,
    required this.imagePath,
  });
}
