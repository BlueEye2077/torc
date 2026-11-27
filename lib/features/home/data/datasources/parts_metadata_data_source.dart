import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:torc/core/constants/app_assets.dart';
import 'package:torc/core/models/errors/app_exception.dart';
import 'package:torc/features/home/data/models/part_metadata_model.dart';

class PartsMetadataDataSource {
  Map<String, PartMetadataModel>? _metaDataCatalog;

  Future<void> _loadPartsMetaData() async {
    final String metaData = await rootBundle.loadString(
      AppAssets.partsMetadataPath,
    );
    _convertAllMetadataToPartMetadataModelCatalog(
      jsonDecode(metaData) as Map<String, dynamic>,
    );
  }

  void _convertAllMetadataToPartMetadataModelCatalog(
    Map<String, dynamic> metaDataCatalog,
  ) {
    _metaDataCatalog = metaDataCatalog.map(
      (key, value) =>
          MapEntry(key.trim().toUpperCase(), PartMetadataModel.fromJson(value)),
    );
  }

  Future<PartMetadataModel> getPartMetaData(String partName) async {
    if (_metaDataCatalog == null) {
      await _loadPartsMetaData();
    }
    final metadata = _metaDataCatalog![partName.trim().toUpperCase()];
    if (metadata == null) {
      throw MetadataNotFoundException(partName);
    }
    return metadata;
  }
}
