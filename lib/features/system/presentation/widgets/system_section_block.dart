import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';

class SystemSectionBlock extends StatelessWidget {
  final String title;
  final Widget child;

  const SystemSectionBlock({
    super.key,
    required this.title,
    required this.child,
  });

  static final Color _borderColor = ColorsManager.textPrimary.withValues(
    alpha: 0.12,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: TextStyles.font10AccentAmberJetBrainsMonoRegular),
        verticalSpace(10),
        DecoratedBox(
          decoration: BoxDecoration(
            color: ColorsManager.surface,
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: child,
        ),
      ],
    );
  }
}

class SystemSectionDivider extends StatelessWidget {
  const SystemSectionDivider({super.key});

  static final Color _dividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.09,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 1, child: ColoredBox(color: _dividerColor));
  }
}

class SystemTelemetryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const SystemTelemetryRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.font10GreyJetBrainsMonoTracking22,
            ),
          ),
          horizontalSpace(16),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: valueColor != null
                  ? TextStyles.font12WhiteJetBrainsMonoRegular.copyWith(
                      color: valueColor,
                    )
                  : TextStyles.font12WhiteJetBrainsMonoRegular,
            ),
          ),
        ],
      ),
    );
  }
}
