import 'package:torc/features/home/domain/entities/analysis_result_entity.dart';

class PartMetadataModel {
  final String displayName;
  final String system;
  final String catalogCode;
  final String searchQuery;
  final List<Specs> specs;

  const PartMetadataModel({
    required this.displayName,
    required this.system,
    required this.catalogCode,
    required this.searchQuery,
    required this.specs,
  });

  factory PartMetadataModel.fromJson(Map<String, dynamic> json) {
    return PartMetadataModel(
      displayName: json['displayName'] as String,
      system: json['system'] as String,
      catalogCode: json['catalogCode'] as String,
      searchQuery: json['searchQuery'] as String,
      specs: List.unmodifiable(
        (json['specs'] as List<dynamic>).map(
          (x) => Specs.fromJson(x as Map<String, dynamic>),
        ),
      ),
    );
  }
}

class Specs {
  final String label;
  final String value;

  const Specs({required this.label, required this.value});

  factory Specs.fromJson(Map<String, dynamic> json) {
    return Specs(
      label: json['label'] as String,
      value: json['value'] as String,
    );
  }

  SpecsEntity toEntity() => SpecsEntity(label: label, value: value);
}
