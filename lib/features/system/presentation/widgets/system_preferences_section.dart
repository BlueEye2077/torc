import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import 'system_section_block.dart';

class SystemPreferencesSection extends StatelessWidget {
  final bool autoSaveScans;
  final ValueChanged<bool> onAutoSaveChanged;
  final VoidCallback onHowItWorksPressed;

  const SystemPreferencesSection({
    super.key,
    required this.autoSaveScans,
    required this.onAutoSaveChanged,
    required this.onHowItWorksPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SystemSectionBlock(
      title: AppStrings.systemSectionPreferences,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AutoSavePreferenceRow(
            autoSaveScans: autoSaveScans,
            onChanged: onAutoSaveChanged,
          ),
          const SystemSectionDivider(),
          _HowItWorksPreferenceRow(onPressed: onHowItWorksPressed),
        ],
      ),
    );
  }
}

class _AutoSavePreferenceRow extends StatelessWidget {
  final bool autoSaveScans;
  final ValueChanged<bool> onChanged;

  const _AutoSavePreferenceRow({
    required this.autoSaveScans,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(!autoSaveScans);
          },
          overlayColor: WidgetStatePropertyAll(
            ColorsManager.accentAmber.withValues(alpha: 0.12),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.systemAutoSaveTitle,
                        style: TextStyles.font14WhiteInterTightMedium,
                      ),
                      verticalSpace(4),
                      Text(
                        AppStrings.systemAutoSaveSubtitle,
                        style: TextStyles.font13GreyInterTightRegular,
                      ),
                    ],
                  ),
                ),
                horizontalSpace(12),
                Switch(
                  value: autoSaveScans,
                  activeThumbColor: ColorsManager.accentAmber,
                  activeTrackColor: ColorsManager.accentAmber.withValues(
                    alpha: 0.35,
                  ),
                  inactiveThumbColor: ColorsManager.textSecondary,
                  inactiveTrackColor: ColorsManager.surfaceAlt,
                  trackOutlineColor: WidgetStatePropertyAll(
                    ColorsManager.textPrimary.withValues(alpha: 0.14),
                  ),
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    onChanged(value);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HowItWorksPreferenceRow extends StatelessWidget {
  final VoidCallback onPressed;

  const _HowItWorksPreferenceRow({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onPressed();
          },
          overlayColor: WidgetStatePropertyAll(
            ColorsManager.accentAmber.withValues(alpha: 0.12),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(56, 60.h)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.systemHowItWorksTitle,
                          style: TextStyles.font14WhiteInterTightMedium,
                        ),
                        verticalSpace(4),
                        Text(
                          AppStrings.systemHowItWorksSubtitle,
                          style: TextStyles.font13GreyInterTightRegular,
                        ),
                      ],
                    ),
                  ),
                  horizontalSpace(12),
                  Text(
                    AppStrings.rightArrow,
                    semanticsLabel: '',
                    style: TextStyles.font12AccentAmberJetBrainsMonoRegular,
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
