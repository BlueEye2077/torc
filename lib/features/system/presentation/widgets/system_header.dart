import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/ready_status_badge.dart';

class SystemHeader extends StatelessWidget {
  const SystemHeader({super.key});

  static final Color _borderColor = ColorsManager.textPrimary.withValues(
    alpha: 0.18,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 16.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  AppStrings.systemTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.font24WhiteInterTightSemiBold,
                ),
              ),
              horizontalSpace(12),
              const ReadyStatusBadge(label: AppStrings.systemStatusOnDevice),
            ],
          ),
        ),
        SizedBox(height: 1, child: ColoredBox(color: _borderColor)),
      ],
    );
  }
}
