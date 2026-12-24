import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';

class SystemFilterBar extends StatelessWidget {
  final List<String> systems;
  final String? selectedSystem;
  final ValueChanged<String?> onSystemSelected;

  const SystemFilterBar({
    super.key,
    required this.systems,
    required this.selectedSystem,
    required this.onSystemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 2.h),
      child: Row(
        children: [
          for (int i = 0; i < systems.length + 1; i++) ...[
            if (i > 0) horizontalSpace(8),
            _SystemFilterChip(
              label: i == 0 ? AppStrings.supportedPartsAll : systems[i - 1],
              isSelected: selectedSystem == (i == 0 ? null : systems[i - 1]),
              onTap: () => onSystemSelected(i == 0 ? null : systems[i - 1]),
            ),
          ],
        ],
      ),
    );
  }
}

class _SystemFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SystemFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  static final Color _inactiveBorderColor = ColorsManager.textPrimary
      .withValues(alpha: 0.14);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          overlayColor: WidgetStatePropertyAll(
            ColorsManager.accentAmber.withValues(alpha: 0.16),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isSelected
                      ? ColorsManager.accentAmber.withValues(alpha: 0.12)
                      : ColorsManager.surface,
                  border: Border.all(
                    color: isSelected
                        ? ColorsManager.accentAmber
                        : _inactiveBorderColor,
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    style: isSelected
                        ? TextStyles.font10AccentAmberJetBrainsMonoRegular
                              .copyWith(letterSpacing: 1.4)
                        : TextStyles.font10GreyJetBrainsMonoTracking14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
