import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../domain/entities/catalog_part_entity.dart';
import 'catalog_part_specs_grid.dart';

class CatalogPartRow extends StatelessWidget {
  final CatalogPartEntity part;
  final bool isExpanded;
  final VoidCallback onTap;

  const CatalogPartRow({
    super.key,
    required this.part,
    required this.isExpanded,
    required this.onTap,
  });

  static final Color _specsDividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.08,
  );

  @override
  Widget build(BuildContext context) {
    final Color barColor = isExpanded
        ? ColorsManager.accentAmber
        : ColorsManager.textSecondary.withValues(alpha: 0.35);

    return Semantics(
      button: true,
      expanded: isExpanded,
      child: Material(
        color: isExpanded ? ColorsManager.surface : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          overlayColor: WidgetStatePropertyAll(
            ColorsManager.accentAmber.withValues(alpha: 0.08),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: barColor, width: 2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 14.h, 20.w, 14.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              part.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.font14WhiteInterTightMedium,
                            ),
                            verticalSpace(4),
                            Text(
                              part.system,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  TextStyles.font10GreyJetBrainsMonoTracking14,
                            ),
                          ],
                        ),
                      ),
                      horizontalSpace(12),
                      Text(
                        part.catalogCode,
                        style: isExpanded
                            ? TextStyles.font12AccentAmberJetBrainsMonoRegular
                            : TextStyles.font12GreyJetBrainsMonoRegular,
                      ),
                      horizontalSpace(8),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: ColorsManager.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: SizedBox(
                          height: 1,
                          child: ColoredBox(color: _specsDividerColor),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(18.w, 12.h, 20.w, 16.h),
                        child: CatalogPartSpecsGrid(specs: part.specs),
                      ),
                    ],
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 200),
                  sizeCurve: Curves.easeOutCubic,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
