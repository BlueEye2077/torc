import '../../domain/entities/system_info_entity.dart';

sealed class SystemState {
  const SystemState();
}

final class SystemInitial extends SystemState {
  const SystemInitial();
}

final class SystemLoading extends SystemState {
  const SystemLoading();
}

final class SystemLoaded extends SystemState {
  final SystemInfoEntity info;
  final bool isClearingLibrary;
  final String? actionErrorMessage;

  const SystemLoaded(
    this.info, {
    this.isClearingLibrary = false,
    this.actionErrorMessage,
  });
}

final class SystemError extends SystemState {
  final String message;

  const SystemError(this.message);
}
