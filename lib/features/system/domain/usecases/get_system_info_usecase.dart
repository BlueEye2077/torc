import '../../../../core/models/result.dart';
import '../entities/system_info_entity.dart';
import '../repos/system_repository.dart';

class GetSystemInfoUseCase {
  final SystemRepository _systemRepository;

  const GetSystemInfoUseCase(this._systemRepository);

  Future<Result<SystemInfoEntity>> call() => _systemRepository.getSystemInfo();
}
