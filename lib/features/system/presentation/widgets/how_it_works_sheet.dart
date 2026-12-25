import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/how_it_works_steps_list.dart';
import '../../../../core/widgets/ready_status_badge.dart';
import '../../../../core/widgets/torc_bottom_sheet_dialog.dart';
import '../../../../core/widgets/torc_outlined_button.dart';

class HowItWorksSheet extends StatelessWidget {
  const HowItWorksSheet({super.key});

  static final Color _dividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.12,
  );

  static Future<void> show(BuildContext context) {
    return showTorcBottomSheetDialog<void>(
      context,
      barrierLabel: AppStrings.dismiss,
      builder: (_) => const HowItWorksSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TorcBottomSheetFrame(
      accentColor: ColorsManager.accentAmber,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReadyStatusBadge(
            label: AppStrings.howItWorks,
            textStyle: TextStyles.font10AccentAmberJetBrainsMonoRegular,
          ),
          verticalSpace(14),
          SizedBox(height: 1, child: ColoredBox(color: _dividerColor)),
          const HowItWorksStepsList(itemVerticalPadding: 18),
          verticalSpace(16),
          TorcOutlinedButton(
            label: AppStrings.gotIt,
            trailingSymbol: AppStrings.closeCross,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
