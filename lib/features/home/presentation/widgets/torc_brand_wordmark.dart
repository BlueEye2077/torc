import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';

class TorcBrandWordmark extends StatelessWidget {
  const TorcBrandWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyles.font48WhiteInterTightSemiBold;

    return Semantics(
      label: AppStrings.appName,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          style: baseStyle,
          children: [
            const TextSpan(text: AppStrings.brandPrefix),
            TextSpan(
              text: AppStrings.brandAccentLetter,
              style: baseStyle.copyWith(color: ColorsManager.textSecondary),
            ),
            TextSpan(
              text: AppStrings.brandDot,
              style: baseStyle.copyWith(color: ColorsManager.accentAmber),
            ),
          ],
        ),
      ),
    );
  }
}
