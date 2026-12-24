import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/nullable_extensions.dart';
import '../../../../core/models/result.dart';
import '../../domain/usecases/classify_part_usecase.dart';
import '../../domain/usecases/pick_part_image_usecase.dart';
import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit(
    this._pickPartImageUseCase,
    this._classifyPartUseCase, {
    this._minAnalyzeDuration = const Duration(milliseconds: 700),
  }) : super(const ScanIdle());

  final PickPartImageUseCase _pickPartImageUseCase;
  final ClassifyPartUseCase _classifyPartUseCase;
  final Duration _minAnalyzeDuration;

  // To check if there is any running process before opening a new one
  int _operationId = 0;

  Future<void> pickPartImage(ImageSource source) async {
    if (state is ScanPicking || state is ScanAnalyzing) return;

    final int opId = ++_operationId;
    emit(const ScanPicking());
    final Result<String?> pickResult = await _pickPartImageUseCase(source);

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
    final (Result<AnalysisResultEntity> analysisResult, _) = await (
      _classifyPartUseCase(imagePath),
      _minAnalyzeDuration > Duration.zero
          ? Future<void>.delayed(_minAnalyzeDuration)
          : Future<void>.value(),
    ).wait;
    if (isClosed || opId != _operationId) return;

    switch (analysisResult) {
      case Success(:final data):
        emit(ScanSuccess(data));
      case Failure(:final error):
        emit(ScanError(error.message));
    }
  }

  void reset() {
    ++_operationId;
    emit(const ScanIdle());
  }
}
