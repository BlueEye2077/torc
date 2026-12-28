import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import '../../../../core/constants/app_assets.dart';
import '../../../../core/models/errors/app_exception.dart';
import '../../../../core/web/torc_web_bridge.dart';
import '../models/analysis_result_model.dart';

class TFLiteDataSource {
  static const int _maxCandidates = 3;
  static const double _minCandidateConfidence = 0.01;
  // Guards against floating point precision issues when checking [0, 1] probabilities.
  static const double _probabilityEpsilon = 1e-5;

  bool _isLoaded = false;
  late List<String> _labels;
  Future<void>? _loadingFuture;

  Future<void> loadModel() async {
    if (_isLoaded) return;

    return _loadingFuture ??= _initModel().whenComplete(() {
      _loadingFuture = null;
    });
  }

  Future<void> _initModel() async {
    try {
      final ByteData modelData = await rootBundle.load(AppAssets.modelPath);
      final Uint8List modelBytes = modelData.buffer.asUint8List(
        modelData.offsetInBytes,
        modelData.lengthInBytes,
      );
      await TorcWebBridge.initModel(modelBytes);

      final String labelsData = await rootBundle.loadString(
        AppAssets.labelsPath,
      );
      final List<String> labels = labelsData
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      if (labels.isEmpty) {
        throw StateError('Labels file is empty.');
      }

      _labels = labels;
      _isLoaded = true;
    } catch (e, st) {
      Error.throwWithStackTrace(ModelLoadException(e), st);
    }
  }

  Future<List<AnalysisResultModel>> analyzeImage(String imagePath) async {
    await loadModel();

    final List<double> probabilities;
    try {
      probabilities = await TorcWebBridge.classifyImage(imagePath);
    } catch (e, st) {
      Error.throwWithStackTrace(InferenceException(e), st);
    }

    if (probabilities.length != _labels.length ||
        probabilities.any(
          (p) =>
              !p.isFinite ||
              p < -_probabilityEpsilon ||
              p > 1.0 + _probabilityEpsilon,
        )) {
      throw const InferenceException('Invalid inference output');
    }

    final List<int> rankedIndices =
        List<int>.generate(probabilities.length, (i) => i)..sort((a, b) {
          final int cmp = probabilities[b].compareTo(probabilities[a]);
          return cmp != 0 ? cmp : a.compareTo(b);
        });

    final List<AnalysisResultModel> candidates = [];
    for (
      int i = 0;
      i < rankedIndices.length && candidates.length < _maxCandidates;
      i++
    ) {
      final int labelIndex = rankedIndices[i];
      final double confidence = probabilities[labelIndex].clamp(0.0, 1.0);
      if (i > 0 && confidence < _minCandidateConfidence) break;
      candidates.add(
        AnalysisResultModel(
          partName: _labels[labelIndex],
          confidence: confidence,
          imagePath: imagePath,
        ),
      );
    }

    return List.unmodifiable(candidates);
  }

  void dispose() {
    _isLoaded = false;
  }
}
