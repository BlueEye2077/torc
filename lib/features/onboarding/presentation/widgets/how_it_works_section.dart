import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import 'how_it_works_step_item.dart';

class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  static final Color _dividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.09,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        verticalSpace(8),
        Text(
          AppStrings.howItWorks,
          style: TextStyles.font10AccentAmberJetBrainsMonoRegular,
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const HowItWorksStepItem(
                  stepNumber: AppStrings.stepOneNumber,
                  title: AppStrings.stepOneTitle,
                  description: AppStrings.stepOneDescription,
                ),
                Divider(height: 1, thickness: 1, color: _dividerColor),
                const HowItWorksStepItem(
                  stepNumber: AppStrings.stepTwoNumber,
                  title: AppStrings.stepTwoTitle,
                  description: AppStrings.stepTwoDescription,
                ),
                Divider(height: 1, thickness: 1, color: _dividerColor),
                const HowItWorksStepItem(
                  stepNumber: AppStrings.stepThreeNumber,
                  title: AppStrings.stepThreeTitle,
                  description: AppStrings.stepThreeDescription,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
