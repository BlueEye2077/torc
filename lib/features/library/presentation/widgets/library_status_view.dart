import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/ready_status_badge.dart';
import '../../../../core/widgets/torc_outlined_button.dart';

class LibraryStatusView extends StatelessWidget {
  final IconData? icon;
  final String label;
  final TextStyle labelStyle;
  final Color? badgeColor;
  final String message;
  final String actionLabel;
  final String? actionTrailingSymbol;
  final VoidCallback onActionPressed;

  const LibraryStatusView({
    super.key,
    this.icon,
    required this.label,
    required this.labelStyle,
    this.badgeColor,
    required this.message,
    required this.actionLabel,
    this.actionTrailingSymbol,
    required this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48.h).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        color: ColorsManager.surface,
                        border: Border.all(
                          color: ColorsManager.textPrimary.withValues(
                            alpha: 0.14,
                          ),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: 24.w,
                        color: ColorsManager.textSecondary,
                      ),
                    ),
                    verticalSpace(20),
                  ],
                  if (badgeColor != null)
                    ReadyStatusBadge(
                      label: label,
                      color: badgeColor!,
                      textStyle: labelStyle,
                    )
                  else
                    Text(label, style: labelStyle),
                  verticalSpace(8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyles.font14GreyInterTightRegular,
                  ),
                  verticalSpace(24),
                  TorcOutlinedButton(
                    label: actionLabel,
                    trailingSymbol: actionTrailingSymbol,
                    onPressed: onActionPressed,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
