import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'colors_manager.dart';
import 'font_weight_helper.dart';

class TextStyles {
  TextStyles._();

  static const String inter = 'Inter';
  static const String interTight = 'InterTight';
  static const String jetBrainsMono = 'JetBrainsMono';

  // First Onboarding Screen
  static TextStyle get font56WhiteInterBold => TextStyle(
    fontFamily: inter,
    fontSize: 56.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.textPrimary,
    height: 1.0,
    letterSpacing: -1.4,
  );
  static TextStyle get font14GreyInterTightRegular => TextStyle(
    fontFamily: interTight,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 22.75 / 14,
    letterSpacing: 0.35,
  );
  static TextStyle get font10GreyJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 1.5,
    letterSpacing: 2.5,
  );
  static TextStyle get font12AccentAmberInterTightSemiBold => TextStyle(
    fontFamily: interTight,
    fontSize: 12.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.accentAmber,
    height: 1.5,
    letterSpacing: 1.8,
  );

  // Second Onboarding Screen
  static TextStyle get font10AccentAmberJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.accentAmber,
    height: 1.5,
    letterSpacing: 2.5,
  );
  static TextStyle get font32AccentAmberJetBrainsMonoMedium => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 32.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.accentAmber,
    height: 1.0,
  );
  static TextStyle get font12WhiteInterTightSemiBold => TextStyle(
    fontFamily: interTight,
    fontSize: 12.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.textPrimary,
    height: 1.5,
    letterSpacing: 1.8,
  );
  static TextStyle get font13GreyInterTightRegular => TextStyle(
    fontFamily: interTight,
    fontSize: 13.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 21.125 / 13,
  );

  // Third Onboarding Screen
  static TextStyle get font22WhiteInterTightBold => TextStyle(
    fontFamily: interTight,
    fontSize: 22.sp,
    fontWeight: FontWeightHelper.bold,
    color: ColorsManager.textPrimary,
    // To Calculate the line-height from figma using line-height / font size
    height: 27.5 / 22,
    letterSpacing: -0.55,
  );
}
