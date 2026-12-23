sealed class AppException implements Exception {
  const AppException();
}

final class ModelLoadException extends AppException {
  /// Preserves the original low-level error (e.g., missing asset or tensor shape
  /// mismatch) for debug logging while the UI still shows a clean generic message.
  final Object? cause;
  const ModelLoadException([this.cause]);

  @override
  String toString() =>
      cause == null ? 'ModelLoadException' : 'ModelLoadException: $cause';
}

final class ImageDecodeException extends AppException {
  const ImageDecodeException();

  @override
  String toString() => 'ImageDecodeException: Failed to decode image';
}

final class InferenceException extends AppException {
  /// Preserves the underlying inference failure details for debug logging.
  final Object? cause;
  const InferenceException([this.cause]);

  @override
  String toString() =>
      cause == null ? 'InferenceException' : 'InferenceException: $cause';
}

final class MetadataNotFoundException extends AppException {
  final String partName;
  const MetadataNotFoundException(this.partName);

  @override
  String toString() => 'MetadataNotFoundException: $partName';
}

final class StorageException extends AppException {
  final Object? cause;
  const StorageException([this.cause]);

  @override
  String toString() =>
      cause == null ? 'StorageException' : 'StorageException: $cause';
}

final class StorageAccessException extends AppException {
  final Object? cause;
  const StorageAccessException([this.cause]);

  @override
  String toString() => cause == null
      ? 'StorageAccessException'
      : 'StorageAccessException: $cause';
}

final class PreferenceSaveException extends AppException {
  const PreferenceSaveException();

  @override
  String toString() => 'PreferenceSaveException: Failed to save preference';
}
