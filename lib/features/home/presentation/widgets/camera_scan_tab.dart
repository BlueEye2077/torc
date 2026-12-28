import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/shared_preference_helper.dart';
import '../../../../core/helpers/url_launcher_helper.dart';
import '../../../../core/widgets/scan_result_view.dart';
import '../../../../core/widgets/torc_error_dialog.dart';
import '../../../library/presentation/cubit/library_cubit.dart';
import '../cubit/scan_cubit.dart';
import '../cubit/scan_state.dart';
import 'scan_analyzing_view.dart';
import 'scan_low_confidence_view.dart';
import 'scan_tab_view.dart';

class CameraScanTab extends StatefulWidget {
  final bool isActive;

  const CameraScanTab({super.key, required this.isActive});

  @override
  State<CameraScanTab> createState() => _CameraScanTabState();
}

class _CameraScanTabState extends State<CameraScanTab> {
  late final Widget _scanTab;
  bool _isLaunchingSearch = false;
  bool _isErrorDialogOpen = false;
  final Set<String> _savingCandidateKeys = <String>{};

  static String _candidateKey(AnalysisResultEntity result) =>
      '${result.imagePath}::${result.partName}';

  @override
  void initState() {
    super.initState();
    _scanTab = ScanTabView(
      key: const ValueKey('scan_tab'),
      onCapturePressed: _onCapturePressed,
      onChooseFromLibraryPressed: _onChooseFromLibraryPressed,
      onSampleSelected: _onSampleSelected,
    );
  }

  void _onCapturePressed() {
    context.read<ScanCubit>().pickPartImage(ImageSource.camera);
  }

  void _onChooseFromLibraryPressed() {
    context.read<ScanCubit>().pickPartImage(ImageSource.gallery);
  }

  void _onSampleSelected(String assetPath) {
    context.read<ScanCubit>().pickSampleImage(assetPath);
  }

  void _onResetScanPressed() {
    context.read<ScanCubit>().reset();
  }

  void _onCandidateSelected(AnalysisResultEntity candidate) {
    context.read<ScanCubit>().selectCandidate(candidate);
  }

  void _onBackToCandidatesPressed() {
    context.read<ScanCubit>().returnToCandidates();
  }

  Future<void> _onSaveCandidatePressed(AnalysisResultEntity result) async {
    final String key = _candidateKey(result);
    if (_savingCandidateKeys.contains(key)) return;
    setState(() => _savingCandidateKeys.add(key));
    try {
      final saveResult = await context.read<LibraryCubit>().saveScan(
        partName: result.partName,
        displayName: result.displayName,
        system: result.system,
        confidence: result.confidence,
        sourceImagePath: result.imagePath,
      );
      if (!mounted) return;
      if (saveResult.saved) {
        context.read<ScanCubit>().markCandidateSaved(
          result.partName,
          imagePath: result.imagePath,
        );
      } else if (saveResult.errorMessage != null) {
        await _showErrorDialog(
          saveResult.errorMessage!,
          title: AppStrings.libraryErrorTitle,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _savingCandidateKeys.remove(key));
      }
    }
  }

  Future<void> _onSearchPartPressed(String searchQuery) async {
    if (_isLaunchingSearch) return;
    _isLaunchingSearch = true;
    try {
      final bool launched = await UrlLauncherHelper.launchWebSearch(
        searchQuery,
      );
      if (!launched && mounted) {
        await _showErrorDialog(
          AppStrings.errorLaunchBrowser,
          title: AppStrings.errorBrowserTitle,
        );
      }
    } finally {
      _isLaunchingSearch = false;
    }
  }

  Future<void> _showErrorDialog(
    String message, {
    String title = AppStrings.errorDialogTitle,
    bool resetOnDismiss = false,
  }) async {
    if (_isErrorDialogOpen || !mounted) return;
    _isErrorDialogOpen = true;
    try {
      await TorcErrorDialog.show(context, title: title, message: message);
    } finally {
      _isErrorDialogOpen = false;
    }
    if (resetOnDismiss &&
        mounted &&
        context.read<ScanCubit>().state is ScanError) {
      _onResetScanPressed();
    }
  }

  void _handleStateListener(BuildContext context, ScanState state) {
    if (state is ScanError) {
      _showErrorDialog(state.message, resetOnDismiss: true);
    } else if (state is ScanSuccess && state.shouldAutoSave) {
      if (SharedPreferenceHelper.getAutoSaveScans()) {
        final result = state.result;
        context.read<LibraryCubit>().saveScan(
          partName: result.partName,
          displayName: result.displayName,
          system: result.system,
          confidence: result.confidence,
          sourceImagePath: result.imagePath,
        );
      }
    }
  }

  static Widget _buildTransition(Widget child, Animation<double> animation) {
    final Animation<Offset> slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(animation);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(position: slideAnimation, child: child),
    );
  }

  Widget _buildActiveView(ScanState state) {
    return switch (state) {
      ScanAnalyzing(:final imagePath) => ScanAnalyzingView(
        key: ValueKey('analyzing_$imagePath'),
        imagePath: imagePath,
        onCancelPressed: _onResetScanPressed,
      ),
      ScanLowConfidence(:final imagePath, :final candidates) =>
        ScanLowConfidenceView(
          key: ValueKey('low_confidence_$imagePath'),
          imagePath: imagePath,
          candidates: candidates,
          onCandidateSelected: _onCandidateSelected,
          onScanAgainPressed: _onResetScanPressed,
        ),
      ScanSuccess(
        :final result,
        :final canReturnToCandidates,
        :final isSavedToLibrary,
      ) => ScanResultView(
        key: ValueKey('result_${result.imagePath}_${result.partName}'),
        result: result,
        onSearchPartPressed: () => _onSearchPartPressed(result.searchQuery),
        onSaveToLibraryPressed: canReturnToCandidates
            ? () => _onSaveCandidatePressed(result)
            : null,
        isSavingToLibrary:
            canReturnToCandidates &&
            _savingCandidateKeys.contains(_candidateKey(result)),
        isSavedToLibrary: canReturnToCandidates && isSavedToLibrary,
        secondaryActionLabel: canReturnToCandidates
            ? AppStrings.backToCandidates
            : AppStrings.newScan,
        onSecondaryActionPressed: canReturnToCandidates
            ? _onBackToCandidatesPressed
            : _onResetScanPressed,
        tertiaryActionLabel: canReturnToCandidates ? AppStrings.newScan : null,
        onTertiaryActionPressed: canReturnToCandidates
            ? _onResetScanPressed
            : null,
      ),
      _ => _scanTab,
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScanCubit, ScanState>(
      listener: _handleStateListener,
      builder: (context, state) {
        // Decide if we should intercept the back button on sub-views
        final bool shouldInterceptBack =
            widget.isActive &&
            (state is ScanSuccess ||
                state is ScanLowConfidence ||
                state is ScanAnalyzing);
        return PopScope(
          // We are not performing a real pop we only change widgets
          canPop: !shouldInterceptBack,
          // Called when the user presses the back button
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || !shouldInterceptBack) return;
            if (state case ScanSuccess(canReturnToCandidates: true)) {
              _onBackToCandidatesPressed();
            } else {
              _onResetScanPressed();
            }
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: _buildTransition,
            child: _buildActiveView(state),
          ),
        );
      },
    );
  }
}
