import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/ready_status_badge.dart';
import '../../../../core/widgets/torc_outlined_button.dart';

class SystemErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetryPressed;

  const SystemErrorView({
    super.key,
    required this.message,
    required this.onRetryPressed,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48.h).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ReadyStatusBadge(
                  label: AppStrings.errorBadge,
                  color: ColorsManager.errorRed,
                  textStyle: TextStyles.font10ErrorRedJetBrainsMonoTracking22,
                ),
                verticalSpace(12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyles.font13GreyInterTightRegular,
                ),
                verticalSpace(24),
                SizedBox(
                  width: 200.w,
                  child: TorcOutlinedButton(
                    label: AppStrings.libraryRetry,
                    onPressed: onRetryPressed,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
