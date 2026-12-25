import '../../../../core/entities/analysis_result_entity.dart';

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

final class ScanLowConfidence extends ScanState {
  final String imagePath;
  final List<AnalysisResultEntity> candidates;

  const ScanLowConfidence({
    required this.imagePath,
    required this.candidates,
  });
}

final class ScanSuccess extends ScanState {
  final AnalysisResultEntity result;
  final bool canReturnToCandidates;
  final bool shouldAutoSave;
  final bool isSavedToLibrary;

  const ScanSuccess(
    this.result, {
    this.canReturnToCandidates = false,
    this.shouldAutoSave = true,
    this.isSavedToLibrary = false,
  });
}

final class ScanError extends ScanState {
  final String message;
  const ScanError(this.message);
}
