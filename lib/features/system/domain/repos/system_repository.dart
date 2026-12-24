import '../../../../core/models/result.dart';
import '../entities/system_info_entity.dart';

abstract class SystemRepository {
  Future<Result<SystemInfoEntity>> getSystemInfo();
  Future<Result<bool>> setAutoSaveScans(bool enabled);
}
