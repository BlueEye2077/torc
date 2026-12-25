import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../helpers/spacing.dart';
import '../theming/colors_manager.dart';
import '../theming/text_styles.dart';
import 'ready_status_badge.dart';
import 'torc_bottom_sheet_dialog.dart';
import 'torc_outlined_button.dart';

class TorcErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String badgeLabel;

  const TorcErrorDialog({
    super.key,
    this.title = AppStrings.errorDialogTitle,
    required this.message,
    this.badgeLabel = AppStrings.errorBadge,
  });

  static final Color _dividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.12,
  );
  static final Color _messageAccentColor = ColorsManager.errorRed.withValues(
    alpha: 0.6,
  );

  static Future<void> show(
    BuildContext context, {
    String title = AppStrings.errorDialogTitle,
    required String message,
    String badgeLabel = AppStrings.errorBadge,
  }) {
    return showTorcBottomSheetDialog<void>(
      context,
      barrierLabel: AppStrings.dismiss,
      builder: (_) => TorcErrorDialog(
        title: title,
        message: message,
        badgeLabel: badgeLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TorcBottomSheetFrame(
      accentColor: ColorsManager.errorRed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: ReadyStatusBadge(
                  label: badgeLabel,
                  color: ColorsManager.errorRed,
                  textStyle: TextStyles.font10ErrorRedJetBrainsMonoTracking22,
                ),
              ),
              horizontalSpace(12),
              Text(
                AppStrings.errorCodeTag,
                style: TextStyles.font10MutedGreyJetBrainsMonoRegular,
              ),
            ],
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
                left: BorderSide(color: _messageAccentColor, width: 2),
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
          TorcOutlinedButton(
            label: AppStrings.dismiss,
            trailingSymbol: AppStrings.closeCross,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
