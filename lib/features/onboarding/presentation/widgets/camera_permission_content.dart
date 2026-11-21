import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/text_styles.dart';

class CameraPermissionContent extends StatelessWidget {
  const CameraPermissionContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(AppAssets.apertureIcon, width: 56.w, height: 56.w),
        verticalSpace(24),
        Text(
          AppStrings.cameraRequired,
          style: TextStyles.font22WhiteInterTightBold,
          textAlign: TextAlign.center,
        ),
        verticalSpace(12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 240.w),
          child: Text(
            AppStrings.cameraPermissionDescription,
            textAlign: TextAlign.center,
            style: TextStyles.font14GreyInterTightRegular,
          ),
        ),
      ],
    );
  }
}
