import 'package:image_cropper/image_cropper.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/theming/colors_manager.dart';

class ImageCropperDataSource {
  final ImageCropper _imageCropper;

  const ImageCropperDataSource(this._imageCropper);

  Future<String?> cropImage(String imagePath) async {
    final croppedFile = await _imageCropper.cropImage(
      sourcePath: imagePath,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: AppStrings.cropPartTitle,
          toolbarColor: ColorsManager.backgroundPrimary,
          toolbarWidgetColor: ColorsManager.textPrimary,
          backgroundColor: ColorsManager.backgroundPrimary,
          activeControlsWidgetColor: ColorsManager.accentAmber,
          cropFrameColor: ColorsManager.accentAmber,
          cropGridColor: ColorsManager.surfaceAlt,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: false,
          freeStyleCropEnabled: true,
          statusBarLight: false,
          navBarLight: false,
        ),
        IOSUiSettings(
          title: AppStrings.cropPartTitle,
        ),
      ],
    );
    return croppedFile?.path;
  }
}
