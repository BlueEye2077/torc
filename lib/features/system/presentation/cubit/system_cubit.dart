import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/result.dart';
import '../../domain/entities/system_info_entity.dart';
import '../../domain/usecases/get_system_info_usecase.dart';
import '../../domain/usecases/set_auto_save_scans_usecase.dart';
import 'system_state.dart';

class SystemCubit extends Cubit<SystemState> {
  final GetSystemInfoUseCase _getSystemInfoUseCase;
  final SetAutoSaveScansUseCase _setAutoSaveScansUseCase;

  int _loadOperationId = 0;
  int _toggleOperationId = 0;
  int _pendingToggleCount = 0;
  Future<void> _toggleQueue = Future<void>.value();

  SystemCubit(this._getSystemInfoUseCase, this._setAutoSaveScansUseCase)
    : super(const SystemInitial());

  Future<void> loadSystemInfo({bool silent = false}) async {
    final int opId = ++_loadOperationId;
    final bool hasLoadedState = state is SystemLoaded;
    if (!silent || !hasLoadedState) {
      emit(const SystemLoading());
    }

    final result = await _getSystemInfoUseCase();
    if (isClosed || opId != _loadOperationId) return;

    switch (result) {
      case Success(:final data):
        if (state case final SystemLoaded current when silent) {
          final SystemInfoEntity mergedInfo = _pendingToggleCount > 0
              ? data.copyWith(autoSaveScans: current.info.autoSaveScans)
              : data;
          emit(
            SystemLoaded(
              mergedInfo,
              isClearingLibrary: current.isClearingLibrary,
              actionErrorMessage: current.actionErrorMessage,
            ),
          );
        } else {
          emit(SystemLoaded(data));
        }
      case Failure(:final error):
        if (!silent || state is! SystemLoaded) {
          emit(SystemError(error.message));
        }
    }
  }

  Future<void> toggleAutoSaveScans(bool enabled) async {
    final SystemState currentState = state;
    if (currentState is! SystemLoaded) return;

    final int toggleId = ++_toggleOperationId;
    _pendingToggleCount++;
    emit(
      SystemLoaded(
        currentState.info.copyWith(autoSaveScans: enabled),
        isClearingLibrary: currentState.isClearingLibrary,
      ),
    );

    final Future<Result<bool>> writeFuture = _toggleQueue.then(
      (_) => _setAutoSaveScansUseCase(enabled),
    );
    _toggleQueue = writeFuture.then((_) {}, onError: (_) {});

    final Result<bool> result;
    try {
      result = await writeFuture;
    } finally {
      _pendingToggleCount--;
    }
    if (isClosed || toggleId != _toggleOperationId) return;

    if (result case Failure(:final error)) {
      if (state case final SystemLoaded latest) {
        emit(
          SystemLoaded(
            latest.info.copyWith(autoSaveScans: !enabled),
            isClearingLibrary: latest.isClearingLibrary,
            actionErrorMessage: error.message,
          ),
        );
      }
    }
  }

  Future<void> clearLibrary(Future<String?> Function() onClearLibrary) async {
    final SystemState currentState = state;
    if (currentState is! SystemLoaded || currentState.isClearingLibrary) {
      return;
    }

    emit(SystemLoaded(currentState.info, isClearingLibrary: true));
    final String? errorMessage = await onClearLibrary();
    if (isClosed) return;

    final SystemInfoEntity latestInfo = switch (state) {
      SystemLoaded(:final info) => info,
      _ => currentState.info,
    };

    if (errorMessage != null) {
      emit(
        SystemLoaded(
          latestInfo,
          isClearingLibrary: false,
          actionErrorMessage: errorMessage,
        ),
      );
      return;
    }

    emit(
      SystemLoaded(
        latestInfo.copyWith(loggedScansCount: 0),
        isClearingLibrary: false,
      ),
    );
    await loadSystemInfo(silent: true);
  }

  void clearActionError() {
    if (state case final SystemLoaded current
        when current.actionErrorMessage != null) {
      emit(
        SystemLoaded(
          current.info,
          isClearingLibrary: current.isClearingLibrary,
        ),
      );
    }
  }
}
