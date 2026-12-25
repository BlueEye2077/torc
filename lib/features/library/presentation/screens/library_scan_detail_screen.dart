import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/navigation_extensions.dart';
import '../../../../core/helpers/url_launcher_helper.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/widgets/scan_result_view.dart';
import '../../../../core/widgets/torc_error_dialog.dart';

class LibraryScanDetailArgs {
  final AnalysisResultEntity result;
  final Object heroTag;

  const LibraryScanDetailArgs({required this.result, required this.heroTag});
}

class LibraryScanDetailScreen extends StatefulWidget {
  final AnalysisResultEntity result;
  final Object heroTag;

  const LibraryScanDetailScreen({
    super.key,
    required this.result,
    required this.heroTag,
  });

  static final Animatable<double> _fadeTween = Tween<double>(
    begin: 0,
    end: 1,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  static final Animatable<Offset> _slideTween = Tween<Offset>(
    begin: const Offset(0, 0.04),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  static Route<void> route({
    required AnalysisResultEntity result,
    required Object heroTag,
    RouteSettings? settings,
  }) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, _, _) =>
          LibraryScanDetailScreen(result: result, heroTag: heroTag),
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(
          opacity: animation.drive(_fadeTween),
          child: SlideTransition(
            position: animation.drive(_slideTween),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<LibraryScanDetailScreen> createState() =>
      _LibraryScanDetailScreenState();
}

class _LibraryScanDetailScreenState extends State<LibraryScanDetailScreen> {
  bool _isLaunchingSearch = false;
  bool _isErrorDialogOpen = false;

  Future<void> _onSearchPartPressed() async {
    if (_isLaunchingSearch) return;
    _isLaunchingSearch = true;
    try {
      final bool launched = await UrlLauncherHelper.launchWebSearch(
        widget.result.searchQuery,
      );
      if (!launched && mounted && !_isErrorDialogOpen) {
        _isErrorDialogOpen = true;
        try {
          await TorcErrorDialog.show(
            context,
            title: AppStrings.errorBrowserTitle,
            message: AppStrings.errorLaunchBrowser,
          );
        } finally {
          _isErrorDialogOpen = false;
        }
      }
    } finally {
      _isLaunchingSearch = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ColorsManager.backgroundPrimary,
        body: ScanResultView(
          result: widget.result,
          heroTag: widget.heroTag,
          secondaryActionLabel: AppStrings.backToLibrary,
          useBottomSafeArea: true,
          onSearchPartPressed: _onSearchPartPressed,
          onSecondaryActionPressed: () => context.pop(),
        ),
      ),
    );
  }
}
