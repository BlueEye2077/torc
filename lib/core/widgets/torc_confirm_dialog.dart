import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../helpers/spacing.dart';
import '../theming/colors_manager.dart';
import '../theming/text_styles.dart';
import 'ready_status_badge.dart';
import 'torc_bottom_sheet_dialog.dart';
import 'torc_outlined_button.dart';

class TorcConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final String badgeLabel;
  final bool isDestructive;

  const TorcConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = AppStrings.cancel,
    this.badgeLabel = AppStrings.confirmActionBadge,
    this.isDestructive = true,
  });

  static final Color _dividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.12,
  );

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = AppStrings.cancel,
    String badgeLabel = AppStrings.confirmActionBadge,
    bool isDestructive = true,
  }) async {
    final bool? result = await showTorcBottomSheetDialog<bool>(
      context,
      barrierLabel: cancelLabel,
      builder: (_) => TorcConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        badgeLabel: badgeLabel,
        isDestructive: isDestructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = isDestructive
        ? ColorsManager.errorRed
        : ColorsManager.accentAmber;
    final TextStyle badgeStyle = isDestructive
        ? TextStyles.font10ErrorRedJetBrainsMonoTracking22
        : TextStyles.font10AccentAmberJetBrainsMonoRegular;

    return TorcBottomSheetFrame(
      accentColor: accentColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReadyStatusBadge(
            label: badgeLabel,
            color: accentColor,
            textStyle: badgeStyle,
          ),
          verticalSpace(14),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyles.font24WhiteInterTightSemiBold,
          ),
          verticalSpace(16),
          SizedBox(height: 1, child: ColoredBox(color: _dividerColor)),
          verticalSpace(16),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: accentColor.withValues(alpha: 0.6),
                  width: 2,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(left: 12.w, top: 2.h, bottom: 2.h),
              child: Text(
                message,
                style: TextStyles.font13LightWhiteJetBrainsMonoRegular,
              ),
            ),
          ),
          verticalSpace(28),
          Row(
            children: [
              Expanded(
                child: TorcOutlinedButton(
                  label: cancelLabel,
                  accentColor: ColorsManager.textSecondary,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: TorcOutlinedButton(
                  label: confirmLabel,
                  accentColor: accentColor,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
