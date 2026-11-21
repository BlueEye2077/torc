import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/colors_manager.dart';

class AnimatedSliderDots extends StatelessWidget {
  final int currentIndex;
  final int totalDots;

  static final Color _inactiveColor = ColorsManager.textPrimary.withValues(
    alpha: 0.4,
  );

  const AnimatedSliderDots({
    super.key,
    required this.currentIndex,
    this.totalDots = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.w,
      children: List.generate(totalDots, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          height: 1.5,
          curve: Curves.easeInOut,
          width: isActive ? 35.w : 24.w,
          decoration: BoxDecoration(
            color: isActive ? ColorsManager.accentAmber : _inactiveColor,
          ),
        );
      }),
    );
  }
}
