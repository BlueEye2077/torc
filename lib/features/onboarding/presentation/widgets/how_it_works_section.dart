import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/how_it_works_steps_list.dart';

class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        verticalSpace(8),
        Text(
          AppStrings.howItWorks,
          style: TextStyles.font10AccentAmberJetBrainsMonoRegular,
        ),
        const Expanded(child: Center(child: HowItWorksStepsList())),
      ],
    );
  }
}
