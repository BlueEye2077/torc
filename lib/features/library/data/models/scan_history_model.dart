import '../../../../core/database/torc_database.dart';
import '../../domain/entities/scan_history_entity.dart';

class ScanHistoryModel {
  final int? id;
  final String partName;
  final String displayName;
  final String system;
  final double confidence;
  final String imagePath;
  final DateTime scannedAt;

  const ScanHistoryModel({
    this.id,
    required this.partName,
    required this.displayName,
    required this.system,
    required this.confidence,
    required this.imagePath,
    required this.scannedAt,
  });

  factory ScanHistoryModel.fromMap(Map<String, Object?> map) {
    return ScanHistoryModel(
      id: map[ScanHistoryTable.colId] as int,
      partName: map[ScanHistoryTable.colPartName] as String,
      displayName: map[ScanHistoryTable.colDisplayName] as String,
      system: map[ScanHistoryTable.colSystem] as String,
      confidence: (map[ScanHistoryTable.colConfidence] as num).toDouble(),
      imagePath: map[ScanHistoryTable.colImagePath] as String,
      scannedAt: DateTime.fromMillisecondsSinceEpoch(
        map[ScanHistoryTable.colScannedAt] as int,
      ),
    );
  }

  Map<String, Object?> toInsertMap() {
    return {
      ScanHistoryTable.colPartName: partName,
      ScanHistoryTable.colDisplayName: displayName,
      ScanHistoryTable.colSystem: system,
      ScanHistoryTable.colConfidence: confidence,
      ScanHistoryTable.colImagePath: imagePath,
      ScanHistoryTable.colScannedAt: scannedAt.millisecondsSinceEpoch,
    };
  }

  ScanHistoryEntity toEntity({
    required String resolvedImagePath,
    int? assignedId,
  }) {
    final int? resolvedId = assignedId ?? id;
    if (resolvedId == null) {
      throw StateError(
        'Cannot convert an unsaved ScanHistoryModel to ScanHistoryEntity without an id.',
      );
    }
    return ScanHistoryEntity(
      id: resolvedId,
      partName: partName,
      displayName: displayName,
      system: system,
      confidence: confidence,
      imagePath: resolvedImagePath,
      scannedAt: scannedAt,
    );
  }
}
