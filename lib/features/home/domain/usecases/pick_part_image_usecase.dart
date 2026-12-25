import 'package:image_picker/image_picker.dart';

import '../../../../core/models/result.dart';
import '../repos/scan_repository.dart';

class PickPartImageUseCase {
  final ScanRepository _scanRepository;
  const PickPartImageUseCase(this._scanRepository);

  Future<Result<String?>> call(ImageSource source) {
    return _scanRepository.pickImage(source);
  }
}
