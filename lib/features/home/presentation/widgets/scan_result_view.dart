import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/helpers/spacing.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/features/home/domain/entities/analysis_result_entity.dart';
import 'package:torc/features/home/presentation/widgets/scan_result_hero_header.dart';
import 'package:torc/features/home/presentation/widgets/scan_result_specs_grid.dart';

class ScanResultView extends StatelessWidget {
  final AnalysisResultEntity result;
  final VoidCallback onSearchPartPressed;
  final VoidCallback onNewScanPressed;

  const ScanResultView({
    super.key,
    required this.result,
    required this.onSearchPartPressed,
    required this.onNewScanPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScanResultHeroHeader(imagePath: result.imagePath),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          result.system,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.font10GreyJetBrainsMonoTracking22,
                        ),
                        verticalSpace(8),
                        Text(
                          result.displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.font36WhiteInterTightSemiBold,
                        ),
                        verticalSpace(20),
                        ScanResultSpecsGrid(
                          confidence: result.confidence,
                          catalogCode: result.catalogCode,
                          specs: result.specs,
                        ),
                        verticalSpace(16),
                        const Spacer(),
                        _TorcSearchButton(
                          onSearchPartPressed: onSearchPartPressed,
                        ),
                        verticalSpace(8),
                        _NewScanButton(onNewScanPressed: onNewScanPressed),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NewScanButton extends StatelessWidget {
  final VoidCallback onNewScanPressed;

  const _NewScanButton({required this.onNewScanPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.lightImpact();
            onNewScanPressed();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Center(
                widthFactor: 1.0,
                child: Text(
                  AppStrings.newScan,
                  style: TextStyles.font11GreyJetBrainsMonoTracking198,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TorcSearchButton extends StatelessWidget {
  final VoidCallback onSearchPartPressed;

  const _TorcSearchButton({required this.onSearchPartPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        HapticFeedback.lightImpact();
        onSearchPartPressed();
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: ColorsManager.accentAmber,
        overlayColor: ColorsManager.accentAmber.withValues(alpha: 0.15),
        minimumSize: const Size(double.infinity, 48),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: ColorsManager.accentAmber, width: 1),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              AppStrings.searchThisPart,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.font14AccentAmberInterTightMedium,
            ),
          ),
          horizontalSpace(8),
          Text(
            AppStrings.rightArrow,
            semanticsLabel: '',
            style: TextStyles.font12AccentAmberJetBrainsMonoRegular,
          ),
        ],
      ),
    );
  }
}
