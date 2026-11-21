import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/spacing.dart';
import 'torc_onboarding_custom_button.dart';

class OnboardingFooter extends StatelessWidget {
  final String buttonTitle;
  final VoidCallback onPressed;
  final Widget? topWidget;

  const OnboardingFooter({
    super.key,
    required this.buttonTitle,
    required this.onPressed,
    this.topWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (topWidget != null) ...[
          topWidget!,
          verticalSpace(20),
        ],
        TorcOnboardingCustomButton(
          buttonTitle: buttonTitle,
          onPressed: onPressed,
        ),
      ],
    );
  }
}
