import 'dart:convert';

import 'package:flutter/services.dart';

import '../constants/app_assets.dart';
import '../models/errors/app_exception.dart';
import '../models/part_metadata_model.dart';

class PartsMetadataDataSource {
  Map<String, PartMetadataModel>? _metaDataCatalog;
  Future<void>? _loadingFuture;

  Future<void> _ensureLoaded() {
    if (_metaDataCatalog != null) return Future<void>.value();
    return _loadingFuture ??= _loadPartsMetaData().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _loadingFuture = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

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
    await _ensureLoaded();
    final metadata = _metaDataCatalog![partName.trim().toUpperCase()];
    if (metadata == null) {
      throw MetadataNotFoundException(partName);
    }
    return metadata;
  }

  Future<List<PartMetadataModel>> getAllPartsMetadata() async {
    await _ensureLoaded();
    final List<PartMetadataModel> parts = _metaDataCatalog!.values.toList()
      ..sort(
        (a, b) =>
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
      );
    return List.unmodifiable(parts);
  }
}
