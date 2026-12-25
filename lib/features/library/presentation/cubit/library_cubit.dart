import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/models/result.dart';
import '../../domain/entities/scan_history_entity.dart';
import '../../domain/usecases/clear_scan_history_usecase.dart';
import '../../domain/usecases/delete_scan_history_usecase.dart';
import '../../domain/usecases/get_scan_detail_usecase.dart';
import '../../domain/usecases/get_scan_history_usecase.dart';
import '../../domain/usecases/save_scan_history_usecase.dart';
import 'library_state.dart';

class LibraryCubit extends Cubit<LibraryState> {
  final GetScanHistoryUseCase _getScanHistoryUseCase;
  final DeleteScanHistoryUseCase _deleteScanHistoryUseCase;
  final SaveScanHistoryUseCase _saveScanHistoryUseCase;
  final GetScanDetailUseCase _getScanDetailUseCase;
  final ClearScanHistoryUseCase _clearScanHistoryUseCase;

  int _loadOperationId = 0;
  int _clearGeneration = 0;

  LibraryCubit(
    this._getScanHistoryUseCase,
    this._deleteScanHistoryUseCase,
    this._saveScanHistoryUseCase,
    this._getScanDetailUseCase,
    this._clearScanHistoryUseCase,
  ) : super(const LibraryInitial());

  Future<void> loadScanHistory() async {
    final int opId = ++_loadOperationId;
    emit(const LibraryLoading());
    final result = await _getScanHistoryUseCase();
    if (isClosed || opId != _loadOperationId) return;
    switch (result) {
      case Success(:final data):
        emit(LibraryLoaded(data));
      case Failure(:final error):
        emit(LibraryError(error.message));
    }
  }

  Future<({bool saved, String? errorMessage})> saveScan({
    required String partName,
    required String displayName,
    required String system,
    required double confidence,
    required String sourceImagePath,
  }) async {
    final int clearGen = _clearGeneration;
    final result = await _saveScanHistoryUseCase(
      partName: partName,
      displayName: displayName,
      system: system,
      confidence: confidence,
      sourceImagePath: sourceImagePath,
    );
    if (isClosed || clearGen != _clearGeneration) {
      return (saved: false, errorMessage: null);
    }
    switch (result) {
      case Success(:final data):
        if (state case LibraryLoaded(:final scanHistoryList)) {
          if (!scanHistoryList.any((item) => item.id == data.id)) {
            emit(LibraryLoaded(List.unmodifiable([data, ...scanHistoryList])));
          }
        } else {
          await loadScanHistory();
          if (isClosed || clearGen != _clearGeneration) {
            return (saved: false, errorMessage: null);
          }
        }
        return (saved: true, errorMessage: null);
      case Failure(:final error):
        // Preserve current Library state; callers decide whether to surface errors.
        return (saved: false, errorMessage: error.message);
    }
  }

  void clearActionError() {
    if (state case LibraryLoaded(
      :final scanHistoryList,
      actionErrorMessage: != null,
    )) {
      emit(LibraryLoaded(scanHistoryList));
    }
  }

  Future<bool> deleteScan(
    ScanHistoryEntity scan, {
    bool removeFromState = true,
  }) async {
    final result = await _deleteScanHistoryUseCase(scan);
    if (isClosed) return false;
    switch (result) {
      case Success():
        if (removeFromState) {
          removeScanFromList(scan.id);
        }
        return true;
      case Failure(:final error):
        if (state case LibraryLoaded(:final scanHistoryList)) {
          emit(
            LibraryLoaded(scanHistoryList, actionErrorMessage: error.message),
          );
        } else {
          emit(LibraryError(error.message));
        }
        return false;
    }
  }

  void removeScanFromList(int scanId) {
    if (isClosed) return;
    if (state case LibraryLoaded(:final scanHistoryList)) {
      emit(
        LibraryLoaded(
          List.unmodifiable(
            scanHistoryList.where((item) => item.id != scanId),
          ),
        ),
      );
    }
  }

  Future<String?> clearAllScans() async {
    final result = await _clearScanHistoryUseCase();
    if (isClosed) return null;
    switch (result) {
      case Success():
        _loadOperationId++;
        _clearGeneration++;
        emit(const LibraryLoaded([]));
        return null;
      case Failure(:final error):
        return error.message;
    }
  }

  Future<Result<AnalysisResultEntity>> getScanDetails(ScanHistoryEntity scan) {
    return _getScanDetailUseCase(scan);
  }
}
