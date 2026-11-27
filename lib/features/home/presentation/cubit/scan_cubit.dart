import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:torc/core/helpers/nullable_extensions.dart';
import 'package:torc/core/models/result.dart';
import 'package:torc/features/home/domain/entities/analysis_result_entity.dart';
import 'package:torc/features/home/domain/usecases/classify_part_usecase.dart';
import 'package:torc/features/home/domain/usecases/pick_part_image_usecase.dart';
import 'package:torc/features/home/presentation/cubit/scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit(this._pickPartImageUseCase, this._classifyPartUseCase)
    : super(const ScanIdle());

  final PickPartImageUseCase _pickPartImageUseCase;
  final ClassifyPartUseCase _classifyPartUseCase;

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
    final Result<AnalysisResultEntity> analysisResult =
        await _classifyPartUseCase(imagePath);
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
