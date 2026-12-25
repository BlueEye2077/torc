import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/navigation_extensions.dart';
import '../../../../core/models/result.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/torc_error_dialog.dart';
import '../../domain/entities/scan_history_entity.dart';
import '../constants/library_table_metrics.dart';
import '../cubit/library_cubit.dart';
import '../cubit/library_state.dart';
import '../screens/library_scan_detail_screen.dart';
import 'library_header.dart';
import 'library_scan_row.dart';
import 'library_status_view.dart';

class LibraryTab extends StatefulWidget {
  final bool isActive;
  final VoidCallback onScanPartPressed;

  const LibraryTab({
    super.key,
    required this.isActive,
    required this.onScanPartPressed,
  });

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  bool _isOpeningDetail = false;
  bool _isErrorDialogOpen = false;

  @override
  void didUpdateWidget(covariant LibraryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      final LibraryState currentState = context.read<LibraryCubit>().state;
      if (currentState case LibraryLoaded(
        actionErrorMessage: final String message,
      )) {
        context.read<LibraryCubit>().clearActionError();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.isActive) {
            _showErrorDialog(message);
          }
        });
      }
    }
  }

  Future<void> _showErrorDialog(String message) async {
    if (_isErrorDialogOpen || !mounted || !widget.isActive) return;
    _isErrorDialogOpen = true;
    try {
      await TorcErrorDialog.show(
        context,
        title: AppStrings.libraryErrorTitle,
        message: message,
      );
    } finally {
      _isErrorDialogOpen = false;
    }
  }

  Future<void> _onScanRowTapped(ScanHistoryEntity scan) async {
    if (_isOpeningDetail || !widget.isActive) return;
    _isOpeningDetail = true;
    try {
      final Result<AnalysisResultEntity> result = await context
          .read<LibraryCubit>()
          .getScanDetails(scan);
      if (!mounted || !widget.isActive) return;
      switch (result) {
        case Success(:final data):
          await context.pushNamed(
            Routes.libraryScanDetailScreen,
            arguments: LibraryScanDetailArgs(
              result: data,
              heroTag: LibraryTableMetrics.heroTagFor(scan.id),
            ),
          );
        case Failure(:final error):
          await _showErrorDialog(error.message);
      }
    } finally {
      _isOpeningDetail = false;
    }
  }

  void _handleStateListener(BuildContext context, LibraryState state) {
    if (!widget.isActive) return;
    if (state case LibraryLoaded(actionErrorMessage: final String message)) {
      context.read<LibraryCubit>().clearActionError();
      _showErrorDialog(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ColorsManager.backgroundPrimary,
      child: SafeArea(
        bottom: false,
        child: BlocConsumer<LibraryCubit, LibraryState>(
          listenWhen: (_, _) => widget.isActive,
          listener: _handleStateListener,
          builder: (context, state) {
            final int scanCount = switch (state) {
              LibraryLoaded(:final scanHistoryList) => scanHistoryList.length,
              _ => 0,
            };

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LibraryHeader(scanCount: scanCount),
                Expanded(child: _buildBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, LibraryState state) {
    return switch (state) {
      LibraryInitial() || LibraryLoading() => Center(
        child: SizedBox(
          width: 24.w,
          height: 24.w,
          child: const CircularProgressIndicator(
            strokeWidth: 1.5,
            color: ColorsManager.accentAmber,
          ),
        ),
      ),
      LibraryError(:final message) => LibraryStatusView(
        label: AppStrings.errorBadge,
        labelStyle: TextStyles.font10ErrorRedJetBrainsMonoTracking22,
        badgeColor: ColorsManager.errorRed,
        message: message,
        actionLabel: AppStrings.libraryRetry,
        onActionPressed: () => context.read<LibraryCubit>().loadScanHistory(),
      ),
      LibraryLoaded(:final scanHistoryList) when scanHistoryList.isEmpty =>
        LibraryStatusView(
          icon: Icons.inventory_2_outlined,
          label: AppStrings.libraryEmptyTitle,
          labelStyle: TextStyles.font10AccentAmberJetBrainsMonoRegular,
          message: AppStrings.libraryEmptySubtitle,
          actionLabel: AppStrings.libraryScanPart,
          actionTrailingSymbol: AppStrings.rightArrow,
          onActionPressed: widget.onScanPartPressed,
        ),
      LibraryLoaded(:final scanHistoryList) => ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: scanHistoryList.length,
        itemBuilder: (context, index) {
          final ScanHistoryEntity scan = scanHistoryList[index];
          return LibraryScanRow(
            key: ValueKey(scan.id),
            scan: scan,
            onTap: () => _onScanRowTapped(scan),
            onDelete: () => context.read<LibraryCubit>().deleteScan(
              scan,
              removeFromState: false,
            ),
            onDismissed: () =>
                context.read<LibraryCubit>().removeScanFromList(scan.id),
            onSemanticDelete: () =>
                context.read<LibraryCubit>().deleteScan(scan),
          );
        },
      ),
    };
  }
}
