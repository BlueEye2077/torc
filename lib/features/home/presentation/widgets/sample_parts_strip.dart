import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/torc_scan_image.dart';

class _SampleItem {
  final String label;
  final String assetPath;

  const _SampleItem({required this.label, required this.assetPath});
}

class SamplePartsStrip extends StatelessWidget {
  final ValueChanged<String> onSampleSelected;

  const SamplePartsStrip({super.key, required this.onSampleSelected});

  static const List<_SampleItem> _samples = <_SampleItem>[
    _SampleItem(
      label: AppStrings.sampleLabelSparkPlug,
      assetPath: AppAssets.sampleSparkPlug,
    ),
    _SampleItem(
      label: AppStrings.sampleLabelBattery,
      assetPath: AppAssets.sampleCarBattery,
    ),
    _SampleItem(
      label: AppStrings.sampleLabelCaliper,
      assetPath: AppAssets.sampleBrakeCaliper,
    ),
    _SampleItem(
      label: AppStrings.sampleLabelAlternator,
      assetPath: AppAssets.sampleAlternator,
    ),
    _SampleItem(
      label: AppStrings.sampleLabelCoffeeCup,
      assetPath: AppAssets.sampleCoffeeCup,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.trySampleParts,
          style: TextStyles.font10MutedGreyJetBrainsMonoRegular.copyWith(
            letterSpacing: 2.0,
          ),
        ),
        verticalSpace(12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < _samples.length; i++) ...[
                _SampleTile(
                  item: _samples[i],
                  onTap: () => onSampleSelected(_samples[i].assetPath),
                ),
                if (i < _samples.length - 1) horizontalSpace(10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SampleTile extends StatelessWidget {
  final _SampleItem item;
  final VoidCallback onTap;

  const _SampleTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final double size = 56.w;
    return Semantics(
      button: true,
      label: AppStrings.trySampleLabel(item.label),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size + 6.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: ColorsManager.surface,
                  border: Border.all(
                    color: ColorsManager.surfaceAlt,
                    width: 1,
                  ),
                ),
                clipBehavior: Clip.hardEdge,
                child: TorcScanImage(
                  imagePath: item.assetPath,
                  fit: BoxFit.cover,
                  cacheWidth: 168,
                  excludeFromSemantics: true,
                ),
              ),
              verticalSpace(6),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyles.font10MutedGreyJetBrainsMonoRegular.copyWith(
                  fontSize: 8.5.sp,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
