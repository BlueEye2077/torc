import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import 'onboarding_background.dart';
import 'onboarding_footer.dart';

class OnboardingScreenContent extends StatelessWidget {
  final VoidCallback onPressed;
  final String buttonTitle;
  final OnboardingBackground onboardingBackground;
  final Widget? footerTopWidget;
  final bool showFooterDivider;
  final Widget child;

  static final Color _footerDividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.18,
  );

  const OnboardingScreenContent({
    super.key,
    required this.onPressed,
    required this.buttonTitle,
    required this.onboardingBackground,
    this.footerTopWidget,
    this.showFooterDivider = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: onboardingBackground),
        SafeArea(
          child: CustomScrollView(
            slivers: [
              // To make the screen scrollable even in stack
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    verticalSpace(32),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32.w),
                        child: child,
                      ),
                    ),
                    if (showFooterDivider) ...[
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: _footerDividerColor,
                      ),
                      verticalSpace(24),
                    ],
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: OnboardingFooter(
                        buttonTitle: buttonTitle,
                        onPressed: onPressed,
                        topWidget: footerTopWidget,
                      ),
                    ),
                    verticalSpace(48),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
