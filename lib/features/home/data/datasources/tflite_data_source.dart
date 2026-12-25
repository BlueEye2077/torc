import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/models/errors/app_exception.dart';
import '../models/analysis_result_model.dart';

class TFLiteDataSource {
  static const int _maxCandidates = 3;
  static const double _minCandidateConfidence = 0.01;
  // This value is equal to 0.00001 to guard against floating point precision issues when checking if the probability is between 0 and 1.
  static const double _probabilityEpsilon = 1e-5;

  Interpreter? _interpreter;
  late List<String> _labels;

  // Guard if we called the load function twice at the same time
  Future<void>? _loadingFuture;

  /// Load the model and the labels file.
  Future<void> loadModel() async {
    if (_interpreter != null) return;

    return _loadingFuture ??= _initModel().whenComplete(() {
      _loadingFuture = null;
    });
  }

  Future<void> _initModel() async {
    // Load both before assigning _interpreter so a partial failure never leaves
    // _interpreter initialized with missing labels.
    Interpreter? interpreter;
    try {
      interpreter = await Interpreter.fromAsset(AppAssets.modelPath);
      final labelsData = await rootBundle.loadString(AppAssets.labelsPath);
      final labels = labelsData
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      final outputShape = interpreter.getOutputTensor(0).shape;
      if (labels.isEmpty ||
          outputShape.length != 2 ||
          outputShape[1] != labels.length) {
        throw StateError(
          'Model output shape $outputShape does not match ${labels.length} labels.',
        );
      }
      _interpreter = interpreter;
      _labels = labels;
    } catch (e, st) {
      interpreter?.close();
      // Wrap the low-level error as [cause] and preserve the original stack trace
      // so AppErrorHandler logs the exact root cause in debug mode while showing
      // a clean model-load error message to the user.
      Error.throwWithStackTrace(ModelLoadException(e), st);
    }
  }

  /// Preprocess an image to match the model preference.
  // static to be able to use it in [Isolate.run]
  static Float32List _preprocessImage(String imagePath) {
    // Load the image from disk and read it
    final bytes = File(imagePath).readAsBytesSync();

    // Decode the image from bytes
    // [frame:0] is a guard if the user chose a gif image to only analyze the first frame
    final img.Image? rawImage;
    try {
      rawImage = img.decodeImage(bytes, frame: 0);
    } on img.ImageException {
      throw const ImageDecodeException();
    } on RangeError {
      throw const ImageDecodeException();
    }

    if (rawImage == null) throw const ImageDecodeException();

    // Resize the image to match the model preference
    final resizedImage = img.copyResize(
      rawImage,
      width: 224,
      height: 224,
      // TensorFlow uses linear interpolation for rescaling images but img package uses nearest by default
      interpolation: .linear,
    );

    // The waited output from the model is [Batch, Height, Width, Channels]
    // The first list is the batch
    // After that we have the outter list which is (y) the height
    // In every index of the (y) list we have a 224 list that represent (x) width
    // the final output will we a list of y and inside every index of y we have a list that have all x the pixel values with that y index value

    // Used Float32List because the model learned on float32
    final inputBuffer = Float32List(1 * 224 * 224 * 3);
    int index = 0;
    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final pixel = resizedImage.getPixel(x, y);
        inputBuffer[index++] = pixel.r.toDouble();
        inputBuffer[index++] = pixel.g.toDouble();
        inputBuffer[index++] = pixel.b.toDouble();
      }
    }
    return inputBuffer;
  }

  /// Analyze the image and return the top predicted candidates ordered by confidence.
  Future<List<AnalysisResultModel>> analyzeImage(String imagePath) async {
    await loadModel();

    // Sending the heavy work for the CPU to avoid blocking the UI thread
    final input = await Isolate.run(() => _preprocessImage(imagePath));

    final interpreter = _interpreter;
    if (interpreter == null) {
      throw const InferenceException('Interpreter disposed');
    }

    final output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

    // The buffer is like a ready low-level data ready for the model to use instead of the complicated array used eariler that the model needs to handle it first
    try {
      interpreter.run(input.buffer, output);
      // st shows a some helpful data about the error to show as a debug message
    } catch (e, st) {
      Error.throwWithStackTrace(InferenceException(e), st);
    }

    final List<double> probabilities = output[0];
    if (probabilities.isEmpty ||
        probabilities.any(
          (p) =>
              !p.isFinite ||
              p < -_probabilityEpsilon ||
              p > 1.0 + _probabilityEpsilon,
        )) {
      throw const InferenceException('Invalid inference output');
    }

    // Instead of sorting the probabilities directly and loose track of the labels we sort the indices of the probabilities and then use them to get the labels and the probabilities
    final List<int> rankedIndices =
        // Create a list of indices from 0 to probabilities.length -1
        List<int>.generate(probabilities.length, (i) => i)..sort((a, b) {
          // Sort the indices acending by the probabilities using b.compareTo(a) 
          final int cmp = probabilities[b].compareTo(probabilities[a]);
          // if the result is positive switch between them otherwise keep the order as it is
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
    _interpreter?.close();
    _interpreter = null;
  }
}
