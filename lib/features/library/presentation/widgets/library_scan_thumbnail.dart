import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/colors_manager.dart';
import '../../../../core/widgets/torc_scan_image.dart';
import '../constants/library_table_metrics.dart';

class LibraryScanThumbnail extends StatelessWidget {
  final String imagePath;
  final Object heroTag;

  const LibraryScanThumbnail({
    super.key,
    required this.imagePath,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final double size = LibraryTableMetrics.thumbnailSizeDesign.w;
    return Hero(
      tag: heroTag,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: ColorsManager.surfaceAlt,
          border: Border.all(
            color: ColorsManager.textPrimary.withValues(alpha: 0.09),
            width: 1,
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: TorcScanImage(
          imagePath: imagePath,
          fit: BoxFit.cover,
          cacheWidth: 192,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 20.w,
              color: ColorsManager.textSecondary.withValues(alpha: 0.6),
            ),
          ),
        ),
      ),
    );
  }
}
