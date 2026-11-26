import 'package:torc/features/home/domain/entities/analysis_result_entity.dart';

sealed class ScanState {
  const ScanState();
}

final class ScanIdle extends ScanState {
  const ScanIdle();
}

final class ScanPicking extends ScanState {
  const ScanPicking();
}

final class ScanAnalyzing extends ScanState {
  final String imagePath;
  const ScanAnalyzing(this.imagePath);
}

final class ScanSuccess extends ScanState {
  final AnalysisResultEntity result;
  const ScanSuccess(this.result);
}

final class ScanError extends ScanState {
  final String message;
  const ScanError(this.message);
}
