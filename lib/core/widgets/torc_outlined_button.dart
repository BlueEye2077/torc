import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/helpers/spacing.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';

class TorcOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final String? trailingSymbol;
  final TextStyle? labelStyle;

  const TorcOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingSymbol,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    final String? trailing = trailingSymbol;
    final bool hasTrailing = trailing != null;

    return OutlinedButton(
      onPressed: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: ColorsManager.accentAmber,
        overlayColor: ColorsManager.accentAmber.withValues(alpha: 0.15),
        minimumSize: Size(double.infinity, math.max(48, 52.h)),
        padding: EdgeInsets.symmetric(
          horizontal: hasTrailing ? 20.w : 16.w,
          vertical: hasTrailing ? 16.h : 14.h,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: ColorsManager.accentAmber, width: 1),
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
                    style:
                        labelStyle ??
                        TextStyles.font14AccentAmberInterTightMedium,
                  ),
                ),
                horizontalSpace(8),
                Text(
                  trailing,
                  semanticsLabel: '',
                  style: TextStyles.font12AccentAmberJetBrainsMonoRegular,
                ),
              ],
            )
          : Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  labelStyle ?? TextStyles.font12AccentAmberInterTightSemiBold,
            ),
    );
  }
}
