import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';

class OnboardingBrandingHeader extends StatelessWidget {
  const OnboardingBrandingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppStrings.appName, style: TextStyles.font56WhiteInterBold),
        verticalSpace(20),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 220.w),
          child: Text(
            AppStrings.onboardingTagline,
            style: TextStyles.font14GreyInterTightRegular,
          ),
        ),
        verticalSpace(16),
        SizedBox(
          width: 32.w,
          height: 1,
          child: const ColoredBox(color: ColorsManager.accentAmber),
        ),
      ],
    );
  }
}
