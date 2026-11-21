import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';

class TorcOnboardingCustomButton extends StatelessWidget {
  final String buttonTitle;
  final VoidCallback onPressed;

  const TorcOnboardingCustomButton({
    super.key,
    required this.buttonTitle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: ColorsManager.accentAmber,
        overlayColor: ColorsManager.accentAmber.withValues(alpha: 0.15),
        minimumSize: Size(double.infinity, math.max(48, 52.h)),
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: ColorsManager.accentAmber, width: 1),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      child: Text(
        buttonTitle,
        style: TextStyles.font12AccentAmberInterTightSemiBold,
      ),
    );
  }
}
