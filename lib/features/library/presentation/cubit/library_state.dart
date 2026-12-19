import '../../domain/entities/scan_history_entity.dart';

sealed class LibraryState {
  const LibraryState();
}

final class LibraryInitial extends LibraryState {
  const LibraryInitial();
}

final class LibraryLoading extends LibraryState {
  const LibraryLoading();
}

final class LibraryLoaded extends LibraryState {
  final List<ScanHistoryEntity> scanHistoryList;
  final String? actionErrorMessage;
  const LibraryLoaded(this.scanHistoryList, {this.actionErrorMessage});
}

final class LibraryError extends LibraryState {
  final String message;
  const LibraryError(this.message);
}
