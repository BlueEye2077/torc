import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../constants/library_table_metrics.dart';

class LibraryHeader extends StatelessWidget {
  final int scanCount;

  const LibraryHeader({super.key, required this.scanCount});

  @override
  Widget build(BuildContext context) {
    final String countLabel =
        '$scanCount ${scanCount == 1 ? AppStrings.scanSingular : AppStrings.scansPlural}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 16.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.libraryTitle,
                style: TextStyles.font24WhiteInterTightSemiBold,
              ),
              Text(
                countLabel,
                style: TextStyles.font12GreyJetBrainsMonoRegular,
              ),
            ],
          ),
        ),
        const _LibraryTableHeader(),
        Container(
          height: 1,
          color: ColorsManager.textPrimary.withValues(alpha: 0.18),
        ),
      ],
    );
  }
}

class _LibraryTableHeader extends StatelessWidget {
  const _LibraryTableHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: 10.h,
        right: LibraryTableMetrics.rowRightPaddingDesign.w,
      ),
      child: Row(
        children: [
          horizontalSpace(
            LibraryTableMetrics.columnGapDesign +
                LibraryTableMetrics.leadingColumnWidth,
          ),
          Expanded(
            child: Text(
              AppStrings.libraryColPart,
              style: TextStyles.font10GreyJetBrainsMonoTracking22,
            ),
          ),
          horizontalSpace(LibraryTableMetrics.columnGapDesign),
          SizedBox(
            width: LibraryTableMetrics.confColumnWidthDesign.w,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                AppStrings.libraryColConf,
                maxLines: 1,
                style: TextStyles.font10GreyJetBrainsMonoTracking22,
              ),
            ),
          ),
          horizontalSpace(LibraryTableMetrics.columnGapDesign),
          SizedBox(
            width: LibraryTableMetrics.loggedColumnWidthDesign.w,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                AppStrings.libraryColLogged,
                maxLines: 1,
                style: TextStyles.font10GreyJetBrainsMonoTracking22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
