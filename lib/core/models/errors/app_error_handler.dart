import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../../constants/app_strings.dart';
import 'app_exception.dart';
import 'error_model.dart';

class AppErrorHandler {
  AppErrorHandler._();

  static AppErrorModel handle(Object error, [StackTrace? stackTrace]) {
    if (error is ParallelWaitError) {
      final AsyncError? firstError = _extractFirstParallelError(error);
      if (firstError != null) {
        return handle(firstError.error, firstError.stackTrace);
      }
    }

    if (kDebugMode) {
      debugPrint('Torc Error: $error');
      if (stackTrace != null) debugPrintStack(stackTrace: stackTrace);
    }

    return switch (error) {
      AppException() => _handleAppException(error),
      DatabaseException() => const AppErrorModel(
        AppStrings.errorDatabaseFailed,
      ),
      PlatformException() => _handlePlatformException(error),
      FileSystemException() => const AppErrorModel(
        AppStrings.errorImageReadFailed,
      ),
      FormatException() => const AppErrorModel(AppStrings.errorInvalidData),
      _ => const AppErrorModel(AppStrings.errorUnexpected),
    };
  }

  static AppErrorModel _handleAppException(AppException error) {
    return switch (error) {
      ModelLoadException() => const AppErrorModel(
        AppStrings.errorModelLoadFailed,
      ),
      ImageDecodeException() => const AppErrorModel(
        AppStrings.errorImageDecodeFailed,
      ),
      InferenceException() => const AppErrorModel(
        AppStrings.errorInferenceFailed,
      ),
      MetadataNotFoundException() => const AppErrorModel(
        AppStrings.errorMetadataNotFound,
      ),
      StorageException() => const AppErrorModel(
        AppStrings.errorImageSaveFailed,
      ),
      StorageAccessException() => const AppErrorModel(
        AppStrings.errorStorageAccessFailed,
      ),
      PreferenceSaveException() => const AppErrorModel(
        AppStrings.errorSavePreference,
      ),
    };
  }

  static AsyncError? _extractFirstParallelError(ParallelWaitError error) {
    return switch (error.errors) {
      (final AsyncError? e1, final AsyncError? e2) => e1 ?? e2,
      (final AsyncError? e1, final AsyncError? e2, final AsyncError? e3) =>
        e1 ?? e2 ?? e3,
      _ => null,
    };
  }

  static AppErrorModel _handlePlatformException(PlatformException error) {
    return switch (error.code) {
      'camera_access_denied' => const AppErrorModel(
        AppStrings.errorCameraDenied,
      ),
      'photo_access_denied' => const AppErrorModel(AppStrings.errorPhotoDenied),
      'camera_access_restricted' || 'photo_access_restricted' =>
        const AppErrorModel(AppStrings.errorAccessRestricted),
      'invalid_image' => const AppErrorModel(AppStrings.errorInvalidImage),
      'no_available_camera' ||
      'cannot_create_file' ||
      'io_error' => const AppErrorModel(AppStrings.errorImagePickFailed),
      _ => const AppErrorModel(AppStrings.errorUnexpected),
    };
  }
}
