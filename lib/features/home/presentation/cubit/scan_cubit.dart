import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/nullable_extensions.dart';
import '../../../../core/models/result.dart';
import '../../domain/usecases/classify_part_usecase.dart';
import '../../domain/usecases/crop_sample_image_usecase.dart';
import '../../domain/usecases/pick_part_image_usecase.dart';
import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  static const double defaultMinConfidence = 0.60;

  ScanCubit(
    this._pickPartImageUseCase,
    this._cropSampleImageUseCase,
    this._classifyPartUseCase, {
    this._minAnalyzeDuration = const Duration(milliseconds: 700),
    this._minConfidence = defaultMinConfidence,
  }) : super(const ScanIdle());

  final PickPartImageUseCase _pickPartImageUseCase;
  final CropSampleImageUseCase _cropSampleImageUseCase;
  final ClassifyPartUseCase _classifyPartUseCase;
  final Duration _minAnalyzeDuration;
  final double _minConfidence;

  // To check if there is any running process before opening a new one
  int _operationId = 0;
  // To store the last low confidence state so we can return to it if the user wants to see the candidates again
  ScanLowConfidence? _lastLowConfidenceState;
  // To store the part names that have been saved to the library so we can mark them as saved when returning to the candidates
  final Set<String> _savedCandidatePartNames = <String>{};

  Future<void> pickPartImage(ImageSource source) {
    return _runPickFlow(() => _pickPartImageUseCase(source));
  }

  Future<void> pickSampleImage(String assetPath) {
    return _runPickFlow(() => _cropSampleImageUseCase(assetPath));
  }

  Future<void> _runPickFlow(
    Future<Result<String?>> Function() pickAction,
  ) async {
    if (state is ScanPicking || state is ScanAnalyzing) return;

    final int opId = ++_operationId;
    _lastLowConfidenceState = null;
    _savedCandidatePartNames.clear();
    emit(const ScanPicking());
    final Result<String?> pickResult = await pickAction();

    if (isClosed || opId != _operationId) return;

    switch (pickResult) {
      case Success(:final data):
        if (data.isNullOrEmpty()) {
          emit(const ScanIdle());
          return;
        }
        await _analyzePartImage(data!, opId);

      case Failure(:final error):
        emit(ScanError(error.message));
    }
  }

  Future<void> _analyzePartImage(String imagePath, int opId) async {
    emit(ScanAnalyzing(imagePath));
    final (Result<List<AnalysisResultEntity>> analysisResult, _) = await (
      _classifyPartUseCase(imagePath),
      _minAnalyzeDuration > Duration.zero
          ? Future<void>.delayed(_minAnalyzeDuration)
          : Future<void>.value(),
    ).wait;
    if (isClosed || opId != _operationId) return;

    switch (analysisResult) {
      case Success(:final data):
        if (data.isEmpty) {
          emit(const ScanError(AppStrings.errorInferenceFailed));
          return;
        }
        final AnalysisResultEntity topMatch = data.first;
        if (topMatch.confidence >= _minConfidence) {
          _lastLowConfidenceState = null;
          emit(ScanSuccess(topMatch));
        } else {
          final lowConfidence = ScanLowConfidence(
            imagePath: imagePath,
            candidates: data,
          );
          _lastLowConfidenceState = lowConfidence;
          emit(lowConfidence);
        }
      case Failure(:final error):
        emit(ScanError(error.message));
    }
  }

  void selectCandidate(AnalysisResultEntity candidate) {
    if (state case final ScanLowConfidence current) {
      AnalysisResultEntity? canonicalCandidate;
      for (final AnalysisResultEntity item in current.candidates) {
        if (item.partName == candidate.partName) {
          canonicalCandidate = item;
          break;
        }
      }
      if (canonicalCandidate == null) return;

      emit(
        ScanSuccess(
          canonicalCandidate,
          canReturnToCandidates: true,
          shouldAutoSave: false,
          isSavedToLibrary: _savedCandidatePartNames.contains(
            canonicalCandidate.partName,
          ),
        ),
      );
    }
  }

  void markCandidateSaved(String partName, {required String imagePath}) {
    if (_lastLowConfidenceState?.imagePath != imagePath) return;
    _savedCandidatePartNames.add(partName);
    if (state case final ScanSuccess current
        when current.canReturnToCandidates &&
            current.result.imagePath == imagePath &&
            current.result.partName == partName &&
            !current.isSavedToLibrary) {
      emit(
        ScanSuccess(
          current.result,
          canReturnToCandidates: true,
          shouldAutoSave: false,
          isSavedToLibrary: true,
        ),
      );
    }
  }

  void clearSavedCandidates() {
    _savedCandidatePartNames.clear();
    if (state case final ScanSuccess current when current.isSavedToLibrary) {
      emit(
        ScanSuccess(
          current.result,
          canReturnToCandidates: current.canReturnToCandidates,
          shouldAutoSave: false,
          isSavedToLibrary: false,
        ),
      );
    }
  }

  void returnToCandidates() {
    if (state case ScanSuccess(canReturnToCandidates: true)) {
      final ScanLowConfidence? lowConfidence = _lastLowConfidenceState;
      if (lowConfidence != null) {
        emit(lowConfidence);
      } else {
        reset();
      }
    }
  }

  void reset() {
    ++_operationId;
    _lastLowConfidenceState = null;
    _savedCandidatePartNames.clear();
    emit(const ScanIdle());
  }
}
