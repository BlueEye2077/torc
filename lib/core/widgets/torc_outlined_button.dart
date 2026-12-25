import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/spacing.dart';
import '../theming/colors_manager.dart';
import '../theming/text_styles.dart';

class TorcOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final String? trailingSymbol;
  final TextStyle? labelStyle;
  final Color accentColor;

  const TorcOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingSymbol,
    this.labelStyle,
    this.accentColor = ColorsManager.accentAmber,
  });

  @override
  Widget build(BuildContext context) {
    final String? trailing = trailingSymbol;
    final bool hasTrailing = trailing != null;
    final bool isEnabled = onPressed != null;
    final Color effectiveColor = isEnabled
        ? accentColor
        : accentColor.withValues(alpha: 0.35);

    final TextStyle resolvedLabelStyle =
        (labelStyle ??
                (hasTrailing
                    ? TextStyles.font14AccentAmberInterTightMedium
                    : TextStyles.font12AccentAmberInterTightSemiBold))
            .copyWith(
              color: labelStyle != null && isEnabled
                  ? labelStyle!.color
                  : effectiveColor,
            );

    return OutlinedButton(
      onPressed: isEnabled
          ? () {
              HapticFeedback.lightImpact();
              onPressed!();
            }
          : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: effectiveColor,
        disabledForegroundColor: effectiveColor,
        overlayColor: accentColor.withValues(alpha: 0.15),
        minimumSize: Size(double.infinity, math.max(48, 52.h)),
        padding: EdgeInsets.symmetric(
          horizontal: hasTrailing ? 20.w : 16.w,
          vertical: hasTrailing ? 16.h : 14.h,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: BorderSide(color: effectiveColor, width: 1),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      child: hasTrailing
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: resolvedLabelStyle,
                  ),
                ),
                horizontalSpace(8),
                Text(
                  trailing,
                  semanticsLabel: '',
                  style: TextStyles.font12AccentAmberJetBrainsMonoRegular
                      .copyWith(color: effectiveColor),
                ),
              ],
            )
          : Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: resolvedLabelStyle,
            ),
    );
  }
}
