import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/spacing.dart';
import '../theming/text_styles.dart';

class HowItWorksStepItem extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String description;
  final double verticalPadding;

  const HowItWorksStepItem({
    super.key,
    required this.stepNumber,
    required this.title,
    required this.description,
    this.verticalPadding = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stepNumber,
            style: TextStyles.font32AccentAmberJetBrainsMonoMedium,
          ),
          horizontalSpace(20),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: TextStyles.font12WhiteInterTightSemiBold),
                  verticalSpace(4),
                  Text(
                    description,
                    style: TextStyles.font13GreyInterTightRegular,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
