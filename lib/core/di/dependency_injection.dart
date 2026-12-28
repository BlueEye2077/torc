import 'package:get_it/get_it.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../features/home/data/datasources/image_cropper_data_source.dart';
import '../../features/home/data/datasources/image_picker_data_source.dart';
import '../../features/home/data/datasources/tflite_data_source.dart';
import '../../features/home/data/repos/scan_repository_impl.dart';
import '../../features/home/domain/repos/scan_repository.dart';
import '../../features/home/domain/usecases/classify_part_usecase.dart';
import '../../features/home/domain/usecases/crop_sample_image_usecase.dart';
import '../../features/home/domain/usecases/pick_part_image_usecase.dart';
import '../../features/home/presentation/cubit/scan_cubit.dart';
import '../../features/library/data/datasources/library_local_data_source.dart';
import '../../features/library/data/repos/library_repository_impl.dart';
import '../../features/library/domain/repos/library_repository.dart';
import '../../features/library/domain/usecases/clear_scan_history_usecase.dart';
import '../../features/library/domain/usecases/delete_scan_history_usecase.dart';
import '../../features/library/domain/usecases/get_scan_detail_usecase.dart';
import '../../features/library/domain/usecases/get_scan_history_usecase.dart';
import '../../features/library/domain/usecases/save_scan_history_usecase.dart';
import '../../features/library/presentation/cubit/library_cubit.dart';
import '../../features/system/data/datasources/system_local_data_source.dart';
import '../../features/system/data/repos/system_repository_impl.dart';
import '../../features/system/domain/repos/system_repository.dart';
import '../../features/system/domain/usecases/get_system_info_usecase.dart';
import '../../features/system/domain/usecases/set_auto_save_scans_usecase.dart';
import '../../features/system/presentation/cubit/system_cubit.dart';
import '../data/parts_metadata_data_source.dart';
import '../database/torc_database.dart';
import '../storage/scan_image_storage.dart';

final getIt = GetIt.instance;

void setupGetIt() {
  // Core Database
  getIt.registerLazySingleton<TorcDatabase>(
    () => TorcDatabase(),
    dispose: (db) => db.closeDatabase(),
  );

  // Home / Scan
  getIt.registerLazySingleton<ImagePicker>(() => ImagePicker());
  getIt.registerLazySingleton<ImagePickerDataSource>(
    () => ImagePickerDataSource(getIt<ImagePicker>()),
  );
  getIt.registerLazySingleton<TFLiteDataSource>(
    () => TFLiteDataSource(),
    dispose: (ds) => ds.dispose(),
  );
  getIt.registerLazySingleton<PartsMetadataDataSource>(
    () => PartsMetadataDataSource(),
  );
  getIt.registerLazySingleton<ImageCropper>(() => ImageCropper());
  getIt.registerLazySingleton<ImageCropperDataSource>(
    () => ImageCropperDataSource(getIt<ImageCropper>()),
  );
  getIt.registerLazySingleton<ScanRepository>(
    () => ScanRepositoryImpl(
      getIt<ImagePickerDataSource>(),
      getIt<TFLiteDataSource>(),
      getIt<PartsMetadataDataSource>(),
      getIt<ImageCropperDataSource>(),
    ),
  );
  getIt.registerLazySingleton<PickPartImageUseCase>(
    () => PickPartImageUseCase(getIt<ScanRepository>()),
  );
  getIt.registerLazySingleton<CropSampleImageUseCase>(
    () => CropSampleImageUseCase(getIt<ScanRepository>()),
  );
  getIt.registerLazySingleton<ClassifyPartUseCase>(
    () => ClassifyPartUseCase(getIt<ScanRepository>()),
  );
  getIt.registerFactory<ScanCubit>(
    () => ScanCubit(
      getIt<PickPartImageUseCase>(),
      getIt<CropSampleImageUseCase>(),
      getIt<ClassifyPartUseCase>(),
    ),
  );

  // Library
  getIt.registerLazySingleton<LibraryLocalDataSource>(
    () => LibraryLocalDataSource(getIt<TorcDatabase>()),
  );
  getIt.registerLazySingleton<ScanImageStorage>(() => ScanImageStorage());
  getIt.registerLazySingleton<LibraryRepository>(
    () => LibraryRepositoryImpl(
      getIt<LibraryLocalDataSource>(),
      getIt<ScanImageStorage>(),
      getIt<PartsMetadataDataSource>(),
    ),
  );
  getIt.registerLazySingleton<GetScanHistoryUseCase>(
    () => GetScanHistoryUseCase(getIt<LibraryRepository>()),
  );
  getIt.registerLazySingleton<SaveScanHistoryUseCase>(
    () => SaveScanHistoryUseCase(getIt<LibraryRepository>()),
  );
  getIt.registerLazySingleton<DeleteScanHistoryUseCase>(
    () => DeleteScanHistoryUseCase(getIt<LibraryRepository>()),
  );
  getIt.registerLazySingleton<GetScanDetailUseCase>(
    () => GetScanDetailUseCase(getIt<LibraryRepository>()),
  );
  getIt.registerLazySingleton<ClearScanHistoryUseCase>(
    () => ClearScanHistoryUseCase(getIt<LibraryRepository>()),
  );
  getIt.registerFactory<LibraryCubit>(
    () => LibraryCubit(
      getIt<GetScanHistoryUseCase>(),
      getIt<DeleteScanHistoryUseCase>(),
      getIt<SaveScanHistoryUseCase>(),
      getIt<GetScanDetailUseCase>(),
      getIt<ClearScanHistoryUseCase>(),
    ),
  );

  // System
  getIt.registerLazySingleton<SystemLocalDataSource>(
    () => SystemLocalDataSource(
      getIt<TorcDatabase>(),
      getIt<ScanImageStorage>(),
      getIt<PartsMetadataDataSource>(),
    ),
  );
  getIt.registerLazySingleton<SystemRepository>(
    () => SystemRepositoryImpl(getIt<SystemLocalDataSource>()),
  );
  getIt.registerLazySingleton<GetSystemInfoUseCase>(
    () => GetSystemInfoUseCase(getIt<SystemRepository>()),
  );
  getIt.registerLazySingleton<SetAutoSaveScansUseCase>(
    () => SetAutoSaveScansUseCase(getIt<SystemRepository>()),
  );
  getIt.registerFactory<SystemCubit>(
    () => SystemCubit(
      getIt<GetSystemInfoUseCase>(),
      getIt<SetAutoSaveScansUseCase>(),
    ),
  );
}
