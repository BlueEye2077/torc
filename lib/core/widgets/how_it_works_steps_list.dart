import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theming/colors_manager.dart';
import 'how_it_works_step_item.dart';

class HowItWorksStepsList extends StatelessWidget {
  final double itemVerticalPadding;

  const HowItWorksStepsList({super.key, this.itemVerticalPadding = 24});

  static final Color _dividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.09,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HowItWorksStepItem(
          stepNumber: AppStrings.stepOneNumber,
          title: AppStrings.stepOneTitle,
          description: AppStrings.stepOneDescription,
          verticalPadding: itemVerticalPadding,
        ),
        Divider(height: 1, thickness: 1, color: _dividerColor),
        HowItWorksStepItem(
          stepNumber: AppStrings.stepTwoNumber,
          title: AppStrings.stepTwoTitle,
          description: AppStrings.stepTwoDescription,
          verticalPadding: itemVerticalPadding,
        ),
        Divider(height: 1, thickness: 1, color: _dividerColor),
        HowItWorksStepItem(
          stepNumber: AppStrings.stepThreeNumber,
          title: AppStrings.stepThreeTitle,
          description: AppStrings.stepThreeDescription,
          verticalPadding: itemVerticalPadding,
        ),
      ],
    );
  }
}
