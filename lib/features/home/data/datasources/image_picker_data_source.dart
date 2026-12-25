import 'package:image_picker/image_picker.dart';

class ImagePickerDataSource {
  static const double _maxImageDimension = 1024;
  static const int _imageQuality = 85;

  final ImagePicker _picker;

  const ImagePickerDataSource(this._picker);

  Future<String?> pickImage({required ImageSource source}) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      // This option does not work but it depnds on the accual phone camera default option
      preferredCameraDevice: .rear,
      maxWidth: _maxImageDimension,
      maxHeight: _maxImageDimension,
      imageQuality: _imageQuality,
    );
    return file?.path;
  }
}
