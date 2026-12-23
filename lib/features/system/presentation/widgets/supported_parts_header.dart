import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';

class SupportedPartsHeader extends StatelessWidget {
  final String countLabel;
  final VoidCallback onBackPressed;

  const SupportedPartsHeader({
    super.key,
    required this.countLabel,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 12.h, 20.w, 12.h),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackPressed,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.arrow_back,
              size: 20,
              color: ColorsManager.textPrimary,
            ),
          ),
          horizontalSpace(4),
          Expanded(
            child: Text(
              AppStrings.supportedPartsTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.font24WhiteInterTightSemiBold,
            ),
          ),
          horizontalSpace(12),
          Text(countLabel, style: TextStyles.font12GreyJetBrainsMonoRegular),
        ],
      ),
    );
  }
}
