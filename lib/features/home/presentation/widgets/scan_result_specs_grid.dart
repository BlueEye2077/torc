import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/helpers/spacing.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/features/home/domain/entities/analysis_result_entity.dart';

class ScanResultSpecsGrid extends StatelessWidget {
  final double confidence;
  final String catalogCode;
  final List<SpecsEntity> specs;

  const ScanResultSpecsGrid({
    super.key,
    required this.confidence,
    required this.catalogCode,
    required this.specs,
  });

  static final Color _primaryDividerColor = ColorsManager.textPrimary
      .withValues(alpha: 0.18);

  static final Color _subtleDividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.09,
  );

  @override
  Widget build(BuildContext context) {
    final String formattedConfidence =
        '${(confidence * 100).toStringAsFixed(1)} %';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 1, child: ColoredBox(color: _primaryDividerColor)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: _SpecDataCell(
                  label: AppStrings.confidence,
                  value: formattedConfidence,
                ),
              ),
            ),
            horizontalSpace(16),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: _SpecDataCell(
                  label: AppStrings.partCode,
                  value: catalogCode,
                ),
              ),
            ),
          ],
        ),
        if (specs.isNotEmpty)
          SizedBox(height: 1, child: ColoredBox(color: _subtleDividerColor)),
        for (int i = 0; i < specs.length; i += 2) ...[
          if (i > 0)
            SizedBox(height: 1, child: ColoredBox(color: _subtleDividerColor)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: _SpecDataCell(
                    label: specs[i].label,
                    value: specs[i].value,
                  ),
                ),
              ),
              horizontalSpace(16),
              Expanded(
                child: i + 1 < specs.length
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: _SpecDataCell(
                          label: specs[i + 1].label,
                          value: specs[i + 1].value,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SpecDataCell extends StatelessWidget {
  final String label;
  final String value;

  const _SpecDataCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font10GreyJetBrainsMonoTracking22,
        ),
        verticalSpace(6),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font14WhiteJetBrainsMonoRegular,
        ),
      ],
    );
  }
}
