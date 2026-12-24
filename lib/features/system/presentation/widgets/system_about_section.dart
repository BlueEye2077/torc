import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import 'system_section_block.dart';

class SystemAboutSection extends StatelessWidget {
  const SystemAboutSection({super.key});

  static final Color _privacyAccentColor = ColorsManager.accentAmber.withValues(
    alpha: 0.65,
  );

  @override
  Widget build(BuildContext context) {
    final TextStyle wordmarkStyle = TextStyles.font28WhiteInterTightSemiBold;

    return SystemSectionBlock(
      title: AppStrings.systemSectionAbout,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text.rich(
                  TextSpan(
                    style: wordmarkStyle,
                    children: [
                      const TextSpan(text: AppStrings.brandPrefix),
                      TextSpan(
                        text: AppStrings.brandAccentLetter,
                        style: wordmarkStyle.copyWith(
                          color: ColorsManager.accentAmber,
                        ),
                      ),
                      const TextSpan(text: AppStrings.brandDot),
                    ],
                  ),
                ),
                horizontalSpace(12),
                Flexible(
                  child: Text(
                    AppStrings.systemAboutVersion,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.font10GreyJetBrainsMonoTracking14,
                  ),
                ),
              ],
            ),
            verticalSpace(16),
            const SystemSectionDivider(),
            verticalSpace(16),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: _privacyAccentColor, width: 2),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(left: 12.w, top: 2.h, bottom: 2.h),
                child: Text(
                  AppStrings.systemAboutPrivacy,
                  style: TextStyles.font13GreyInterTightRegular,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
