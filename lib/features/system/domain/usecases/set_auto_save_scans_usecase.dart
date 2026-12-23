import '../../../../core/models/result.dart';
import '../repos/system_repository.dart';

class SetAutoSaveScansUseCase {
  final SystemRepository _systemRepository;

  const SetAutoSaveScansUseCase(this._systemRepository);

  Future<Result<bool>> call(bool enabled) =>
      _systemRepository.setAutoSaveScans(enabled);
}
