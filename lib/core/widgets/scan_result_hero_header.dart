import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theming/colors_manager.dart';
import '../theming/text_styles.dart';
import 'ready_status_badge.dart';
import 'torc_scan_image.dart';

class ScanResultHeroHeader extends StatelessWidget {
  final String imagePath;
  final Object? heroTag;
  final String statusLabel;
  final Color statusColor;
  final TextStyle? statusTextStyle;
  final double? height;

  const ScanResultHeroHeader({
    super.key,
    required this.imagePath,
    this.heroTag,
    this.statusLabel = AppStrings.statusIdentified,
    this.statusColor = ColorsManager.accentAmber,
    this.statusTextStyle,
    this.height,
  });

  static final List<Color> _gradientColors = [
    ColorsManager.backgroundPrimary.withValues(alpha: 0.35),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.0),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.45),
    ColorsManager.backgroundPrimary,
  ];

  static const List<double> _gradientStops = [0.0, 0.22, 0.60, 1.0];

  @override
  Widget build(BuildContext context) {
    final Widget imageLayer = ColoredBox(
      color: ColorsManager.surface,
      child: TorcScanImage(
        imagePath: imagePath,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );

    return SizedBox(
      height: height ?? 315.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (heroTag != null)
            Hero(tag: heroTag!, child: imageLayer)
          else
            imageLayer,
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
                  label: statusLabel,
                  color: statusColor,
                  textStyle:
                      statusTextStyle ??
                      TextStyles.font10LightWhiteJetBrainsMonoTracking22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
