import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/scan_result_hero_header.dart';
import '../../../../core/widgets/torc_outlined_button.dart';
import 'low_confidence_candidate_tile.dart';

class ScanLowConfidenceView extends StatelessWidget {
  final String imagePath;
  final List<AnalysisResultEntity> candidates;
  final ValueChanged<AnalysisResultEntity> onCandidateSelected;
  final VoidCallback onScanAgainPressed;

  const ScanLowConfidenceView({
    super.key,
    required this.imagePath,
    required this.candidates,
    required this.onCandidateSelected,
    required this.onScanAgainPressed,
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
              ScanResultHeroHeader(
                imagePath: imagePath,
                height: 220.h,
                statusLabel: AppStrings.statusLowConfidence,
                statusColor: ColorsManager.errorRed,
                statusTextStyle:
                    TextStyles.font10ErrorRedJetBrainsMonoTracking22,
              ),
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
                          AppStrings.lowConfidenceTitle,
                          style: TextStyles.font28WhiteInterTightSemiBold,
                        ),
                        verticalSpace(8),
                        Text(
                          AppStrings.lowConfidenceSubtitle,
                          style: TextStyles.font13GreyInterTightRegular,
                        ),
                        verticalSpace(22),
                        Text(
                          AppStrings.topCandidates,
                          style: TextStyles.font10GreyJetBrainsMonoTracking22,
                        ),
                        verticalSpace(12),
                        for (int i = 0; i < candidates.length; i++) ...[
                          if (i > 0) verticalSpace(10),
                          LowConfidenceCandidateTile(
                            rank: i + 1,
                            candidate: candidates[i],
                            onTap: () => onCandidateSelected(candidates[i]),
                          ),
                        ],
                        verticalSpace(20),
                        const Spacer(),
                        TorcOutlinedButton(
                          label: AppStrings.scanAgain,
                          onPressed: onScanAgainPressed,
                        ),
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
