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

  // Home / Scan Screen
  static TextStyle get font10GreyJetBrainsMonoTracking22 => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 1.5,
    letterSpacing: 2.2,
  );
  static TextStyle get font48WhiteInterTightSemiBold => TextStyle(
    fontFamily: interTight,
    fontSize: 48.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.textPrimary,
    height: 1.0,
    letterSpacing: -1.2,
  );
  static TextStyle get font14GreyJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 1.0,
  );
  static TextStyle get font11LightWhiteJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 11.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textPrimary.withValues(alpha: 0.85),
    height: 1.5,
    letterSpacing: 1.98,
  );
  static TextStyle get font10MutedGreyJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary.withValues(alpha: 0.7),
    height: 1.5,
    letterSpacing: 2.0,
  );
  static TextStyle get font11WhiteJetBrainsMonoNav => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 11.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textPrimary,
    height: 1.5,
    letterSpacing: 2.2,
  );
  static TextStyle get font11GreyJetBrainsMonoNav => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 11.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 1.5,
    letterSpacing: 2.2,
  );
  static TextStyle get font18WhiteInterTightSemiBold => TextStyle(
    fontFamily: interTight,
    fontSize: 18.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.textPrimary,
    height: 1.2,
    letterSpacing: 0.4,
  );

  // Home / Scan Result
  static TextStyle get font10LightWhiteJetBrainsMonoTracking22 => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textPrimary.withValues(alpha: 0.8),
    height: 1.5,
    letterSpacing: 2.2,
  );
  static TextStyle get font36WhiteInterTightSemiBold => TextStyle(
    fontFamily: interTight,
    fontSize: 36.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.textPrimary,
    height: 34.2 / 36,
    letterSpacing: -0.9,
  );
  static TextStyle get font14WhiteJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textPrimary,
    height: 20 / 14,
  );
  static TextStyle get font14AccentAmberInterTightMedium => TextStyle(
    fontFamily: interTight,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.accentAmber,
    height: 20 / 14,
    letterSpacing: 1.96,
  );
  static TextStyle get font12AccentAmberJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 12.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.accentAmber,
    height: 16 / 12,
  );
  static TextStyle get font11GreyJetBrainsMonoTracking198 => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 11.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 16.5 / 11,
    letterSpacing: 1.98,
  );

  // Dialogs
  static TextStyle get font10ErrorRedJetBrainsMonoTracking22 => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.errorRed,
    height: 1.5,
    letterSpacing: 2.2,
  );
  static TextStyle get font24WhiteInterTightSemiBold => TextStyle(
    fontFamily: interTight,
    fontSize: 24.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.textPrimary,
    height: 1.15,
    letterSpacing: -0.6,
  );
  static TextStyle get font13LightWhiteJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 13.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textPrimary.withValues(alpha: 0.85),
    height: 1.65,
  );

  // Library
  static TextStyle get font12GreyJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 12.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 16 / 12,
  );
  static TextStyle get font14WhiteInterTightMedium => TextStyle(
    fontFamily: interTight,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.medium,
    color: ColorsManager.textPrimary,
    height: 19.25 / 14,
  );
  static TextStyle get font10GreyJetBrainsMonoTracking14 => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 1.5,
    letterSpacing: 1.4,
  );
  static TextStyle get font14AccentAmberJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.accentAmber,
    height: 20 / 14,
  );
  static TextStyle get font14GreyJetBrainsMonoTall => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 20 / 14,
  );
  static TextStyle get font10GreyJetBrainsMonoCompact => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 10.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textSecondary,
    height: 12.5 / 10,
  );

  // System
  static TextStyle get font12WhiteJetBrainsMonoRegular => TextStyle(
    fontFamily: jetBrainsMono,
    fontSize: 12.sp,
    fontWeight: FontWeightHelper.regular,
    color: ColorsManager.textPrimary,
    height: 16 / 12,
  );
  static TextStyle get font28WhiteInterTightSemiBold => TextStyle(
    fontFamily: interTight,
    fontSize: 28.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.textPrimary,
    height: 1.0,
    letterSpacing: -0.7,
  );
}
