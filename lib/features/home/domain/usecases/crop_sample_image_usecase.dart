import '../../../../core/models/result.dart';
import '../repos/scan_repository.dart';

class CropSampleImageUseCase {
  final ScanRepository _scanRepository;

  const CropSampleImageUseCase(this._scanRepository);

  Future<Result<String?>> call(String assetPath) {
    return _scanRepository.cropAssetImage(assetPath);
  }
}
