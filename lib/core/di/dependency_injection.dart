import 'package:get_it/get_it.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:torc/features/home/data/datasources/image_cropper_data_source.dart';
import 'package:torc/features/home/data/datasources/image_picker_data_source.dart';
import 'package:torc/features/home/data/datasources/parts_metadata_data_source.dart';
import 'package:torc/features/home/data/datasources/tflite_data_source.dart';
import 'package:torc/features/home/data/repos/scan_repository_impl.dart';
import 'package:torc/features/home/domain/repos/scan_repository.dart';
import 'package:torc/features/home/domain/usecases/classify_part_usecase.dart';
import 'package:torc/features/home/domain/usecases/pick_part_image_usecase.dart';
import 'package:torc/features/home/presentation/cubit/scan_cubit.dart';

final getIt = GetIt.instance;

void setupGetIt() {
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
  getIt.registerLazySingleton<ClassifyPartUseCase>(
    () => ClassifyPartUseCase(getIt<ScanRepository>()),
  );
  getIt.registerFactory<ScanCubit>(
    () =>
        ScanCubit(getIt<PickPartImageUseCase>(), getIt<ClassifyPartUseCase>()),
  );
}
