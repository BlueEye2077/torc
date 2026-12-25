class ScanHistoryEntity {
  final int id;
  final String partName;
  final String displayName;
  final String system;
  final double confidence;
  final String imagePath;
  final DateTime scannedAt;

  const ScanHistoryEntity({
    required this.id,
    required this.partName,
    required this.displayName,
    required this.system,
    required this.confidence,
    required this.imagePath,
    required this.scannedAt,
  });
}
