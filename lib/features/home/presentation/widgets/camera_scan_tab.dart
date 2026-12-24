import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/shared_preference_helper.dart';
import '../../../../core/helpers/url_launcher_helper.dart';
import '../../../../core/widgets/scan_result_view.dart';
import '../../../../core/widgets/torc_error_dialog.dart';
import '../../../library/presentation/cubit/library_cubit.dart';
import '../cubit/scan_cubit.dart';
import '../cubit/scan_state.dart';
import 'scan_analyzing_view.dart';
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

  @override
  void initState() {
    super.initState();
    _scanTab = ScanTabView(
      key: const ValueKey('scan_tab'),
      onCapturePressed: _onCapturePressed,
      onChooseFromLibraryPressed: _onChooseFromLibraryPressed,
    );
  }

  void _onCapturePressed() {
    context.read<ScanCubit>().pickPartImage(ImageSource.camera);
  }

  void _onChooseFromLibraryPressed() {
    context.read<ScanCubit>().pickPartImage(ImageSource.gallery);
  }

  void _onResetScanPressed() {
    context.read<ScanCubit>().reset();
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
    } else if (state is ScanSuccess) {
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
      ScanSuccess(:final result) => ScanResultView(
        key: ValueKey('result_${result.imagePath}'),
        result: result,
        onSearchPartPressed: () => _onSearchPartPressed(result.searchQuery),
        onSecondaryActionPressed: _onResetScanPressed,
      ),
      _ => _scanTab,
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScanCubit, ScanState>(
      listener: _handleStateListener,
      builder: (context, state) {
        // Decide if we should go back to capture widget
        final bool shouldGoBackToBaseWidget =
            widget.isActive && (state is ScanSuccess || state is ScanAnalyzing);
        return PopScope(
          // We are not performing a real pop we only change widgets
          canPop: !shouldGoBackToBaseWidget,
          // Called when the user presses the back button
          onPopInvokedWithResult: (didPop, _) {
            // if we did not pop (close the app) and we need to change to capture widget
            if (!didPop && shouldGoBackToBaseWidget) _onResetScanPressed();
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
