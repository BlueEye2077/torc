import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../domain/entities/scan_history_entity.dart';
import '../constants/library_table_metrics.dart';
import 'library_scan_thumbnail.dart';

class LibraryScanRow extends StatelessWidget {
  final ScanHistoryEntity scan;
  final VoidCallback onTap;
  final Future<bool> Function() onDelete;
  final VoidCallback onDismissed;
  final VoidCallback onSemanticDelete;

  const LibraryScanRow({
    super.key,
    required this.scan,
    required this.onTap,
    required this.onDelete,
    required this.onDismissed,
    required this.onSemanticDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      customSemanticsActions: {
        const CustomSemanticsAction(label: AppStrings.libraryDelete):
            onSemanticDelete,
      },
      child: Dismissible(
        key: ValueKey('dismiss_${scan.id}'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async {
          HapticFeedback.mediumImpact();
          return onDelete();
        },
        onDismissed: (_) => onDismissed(),
        background: const _DeleteSwipeBackground(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            splashColor: ColorsManager.textPrimary.withValues(alpha: 0.05),
            highlightColor: ColorsManager.textPrimary.withValues(alpha: 0.03),
            child: _ScanRowContent(scan: scan),
          ),
        ),
      ),
    );
  }
}

class _ScanRowContent extends StatelessWidget {
  static const double _highConfidenceThreshold = 0.85;

  final ScanHistoryEntity scan;

  const _ScanRowContent({required this.scan});

  static String _formatLoggedTimestamp(DateTime dateTime) {
    final String day = dateTime.day.toString().padLeft(2, '0');
    final String month = dateTime.month.toString().padLeft(2, '0');
    final String hour = dateTime.hour.toString().padLeft(2, '0');
    final String minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day/$month${AppStrings.loggedSeparator}$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final bool isHighConfidence = scan.confidence >= _highConfidenceThreshold;
    final int confidencePercent = (scan.confidence * 100).round().clamp(0, 100);
    final Color barColor = isHighConfidence
        ? ColorsManager.accentAmber
        : ColorsManager.textPrimary.withValues(alpha: 0.18);
    final TextStyle confStyle = isHighConfidence
        ? TextStyles.font14AccentAmberJetBrainsMonoRegular
        : TextStyles.font14GreyJetBrainsMonoTall;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorsManager.textPrimary.withValues(alpha: 0.09),
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: 16.h,
          bottom: 16.h,
          right: LibraryTableMetrics.rowRightPaddingDesign.w,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _LeadingThumbnailSection(scan: scan, barColor: barColor),
            horizontalSpace(LibraryTableMetrics.columnGapDesign),
            Expanded(child: _PartInfoColumn(scan: scan)),
            horizontalSpace(LibraryTableMetrics.columnGapDesign),
            _RightAlignedCell(
              width: LibraryTableMetrics.confColumnWidthDesign.w,
              text: '$confidencePercent%',
              style: confStyle,
            ),
            horizontalSpace(LibraryTableMetrics.columnGapDesign),
            _RightAlignedCell(
              width: LibraryTableMetrics.loggedColumnWidthDesign.w,
              text: _formatLoggedTimestamp(scan.scannedAt),
              style: TextStyles.font10GreyJetBrainsMonoCompact,
            ),
          ],
        ),
      ),
    );
  }
}

class _LeadingThumbnailSection extends StatelessWidget {
  final ScanHistoryEntity scan;
  final Color barColor;

  const _LeadingThumbnailSection({required this.scan, required this.barColor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: LibraryTableMetrics.leadingColumnWidth,
      child: Row(
        children: [
          Container(
            width: LibraryTableMetrics.accentBarWidth,
            height: LibraryTableMetrics.thumbnailSizeDesign.w,
            color: barColor,
          ),
          horizontalSpace(LibraryTableMetrics.columnGapDesign),
          LibraryScanThumbnail(
            imagePath: scan.imagePath,
            heroTag: LibraryTableMetrics.heroTagFor(scan.id),
          ),
        ],
      ),
    );
  }
}

class _PartInfoColumn extends StatelessWidget {
  final ScanHistoryEntity scan;

  const _PartInfoColumn({required this.scan});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          scan.displayName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font14WhiteInterTightMedium,
        ),
        Text(
          scan.system.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font10GreyJetBrainsMonoTracking14,
        ),
      ],
    );
  }
}

class _RightAlignedCell extends StatelessWidget {
  final double width;
  final String text;
  final TextStyle style;

  const _RightAlignedCell({
    required this.width,
    required this.text,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(text, maxLines: 1, style: style),
      ),
    );
  }
}

class _DeleteSwipeBackground extends StatelessWidget {
  const _DeleteSwipeBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ColorsManager.errorRed.withValues(alpha: 0.16),
        border: const Border(
          right: BorderSide(color: ColorsManager.errorRed, width: 2),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(right: 20.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              AppStrings.libraryDelete,
              style: TextStyles.font10ErrorRedJetBrainsMonoTracking22,
            ),
            horizontalSpace(8),
            Icon(
              Icons.delete_outline,
              size: 18.w,
              color: ColorsManager.errorRed,
            ),
          ],
        ),
      ),
    );
  }
}
