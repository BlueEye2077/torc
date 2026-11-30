import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/features/home/presentation/widgets/ready_status_badge.dart';

class ScanResultHeroHeader extends StatelessWidget {
  final String imagePath;

  const ScanResultHeroHeader({super.key, required this.imagePath});

  static final List<Color> _gradientColors = [
    ColorsManager.backgroundPrimary.withValues(alpha: 0.35),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.0),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.45),
    ColorsManager.backgroundPrimary,
  ];

  static const List<double> _gradientStops = [0.0, 0.22, 0.60, 1.0];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 315.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: ColorsManager.surface,
            child: Image.file(
              File(imagePath),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _gradientColors,
                  stops: _gradientStops,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.only(right: 20.w, top: 16.h),
                child: ReadyStatusBadge(
                  label: AppStrings.statusIdentified,
                  textStyle: TextStyles.font10LightWhiteJetBrainsMonoTracking22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
