import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract final class LibraryTableMetrics {
  static const double accentBarWidth = 2;
  static const double thumbnailSizeDesign = 64;
  static const double columnGapDesign = 12;
  static const double confColumnWidthDesign = 48;
  static const double loggedColumnWidthDesign = 88;
  static const double rowRightPaddingDesign = 20;

  static double get leadingColumnWidth =>
      accentBarWidth + columnGapDesign.w + thumbnailSizeDesign.w;

  static String heroTagFor(int scanId) => 'library_scan_$scanId';
}
