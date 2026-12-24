import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/analysis_result_entity.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/text_styles.dart';

class CatalogPartSpecsGrid extends StatelessWidget {
  final List<SpecsEntity> specs;

  const CatalogPartSpecsGrid({super.key, required this.specs});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < specs.length; i += 2) ...[
          if (i > 0) verticalSpace(12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _CompactSpecCell(spec: specs[i])),
              horizontalSpace(16),
              Expanded(
                child: i + 1 < specs.length
                    ? _CompactSpecCell(spec: specs[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CompactSpecCell extends StatelessWidget {
  final SpecsEntity spec;

  const _CompactSpecCell({required this.spec});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          spec.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font10GreyJetBrainsMonoTracking14,
        ),
        verticalSpace(4),
        Text(
          spec.value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font12WhiteJetBrainsMonoRegular,
        ),
      ],
    );
  }
}
