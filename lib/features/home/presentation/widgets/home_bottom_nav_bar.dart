import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  static const List<String> _tabLabels = [
    AppStrings.navCamera,
    AppStrings.navLibrary,
    AppStrings.navSystem,
  ];

  static final Color _topBorderColor = ColorsManager.textPrimary.withValues(
    alpha: 0.18,
  );

  void _handleTabTap(int index) {
    if (currentIndex == index) return;
    HapticFeedback.selectionClick();
    onTabSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ColorsManager.backgroundPrimary,
        border: Border(top: BorderSide(color: _topBorderColor, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 48,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < _tabLabels.length; i++) ...[
                if (i > 0) const _NavBarDivider(),
                Expanded(
                  child: _HomeBottomNavItem(
                    label: _tabLabels[i],
                    isActive: currentIndex == i,
                    onTap: () => _handleTabTap(i),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarDivider extends StatelessWidget {
  const _NavBarDivider();

  static final Color _dividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.09,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SizedBox(
        width: 1,
        height: double.infinity,
        child: ColoredBox(color: _dividerColor),
      ),
    );
  }
}

class _HomeBottomNavItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _HomeBottomNavItem({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: AnimatedOpacity(
              opacity: isActive ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: SizedBox(
                width: 32.w,
                height: 1.5,
                child: const ColoredBox(color: ColorsManager.accentAmber),
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: isActive
                ? TextStyles.font11WhiteJetBrainsMonoNav
                : TextStyles.font11GreyJetBrainsMonoNav,
          ),
        ],
      ),
    );
  }
}
