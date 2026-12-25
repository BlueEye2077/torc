import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';

class LowConfidenceCandidateTile extends StatelessWidget {
  final int rank;
  final AnalysisResultEntity candidate;
  final VoidCallback onTap;

  const LowConfidenceCandidateTile({
    super.key,
    required this.rank,
    required this.candidate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTopCandidate = rank == 1;
    final double normalizedConfidence = candidate.confidence.clamp(0.0, 1.0);
    final String confidenceText =
        '${(normalizedConfidence * 100).toStringAsFixed(1)}%';
    final String rankPrefix = rank.toString().padLeft(2, '0');

    return Semantics(
      button: true,
      label:
          'Rank $rank, ${candidate.displayName}, ${candidate.system}, $confidenceText',
      child: Material(
        color: ColorsManager.surface,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          splashColor: ColorsManager.accentAmber.withValues(alpha: 0.14),
          highlightColor: ColorsManager.accentAmber.withValues(alpha: 0.08),
          child: ExcludeSemantics(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isTopCandidate
                      ? ColorsManager.accentAmber.withValues(alpha: 0.45)
                      : ColorsManager.surfaceAlt,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$rankPrefix${AppStrings.loggedSeparator}${candidate.system}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.font10GreyJetBrainsMonoTracking22,
                        ),
                      ),
                      horizontalSpace(12),
                      Text(
                        confidenceText,
                        style: isTopCandidate
                            ? TextStyles.font14AccentAmberJetBrainsMonoRegular
                            : TextStyles.font14GreyJetBrainsMonoTall,
                      ),
                      horizontalSpace(8),
                      Text(
                        AppStrings.rightArrow,
                        style: TextStyles.font12GreyJetBrainsMonoRegular,
                      ),
                    ],
                  ),
                  verticalSpace(6),
                  Text(
                    candidate.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.font18WhiteInterTightSemiBold,
                  ),
                  verticalSpace(10),
                  SizedBox(
                    height: 2,
                    width: double.infinity,
                    child: ColoredBox(
                      color: ColorsManager.surfaceAlt,
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: normalizedConfidence,
                        heightFactor: 1.0,
                        child: ColoredBox(
                          color: isTopCandidate
                              ? ColorsManager.accentAmber
                              : ColorsManager.textSecondary.withValues(
                                  alpha: 0.65,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
