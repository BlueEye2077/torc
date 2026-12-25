import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/theming/text_styles.dart';
import '../utils/system_formatters.dart';
import 'system_section_block.dart';

class SystemNeuralEngineSection extends StatelessWidget {
  final int supportedPartsCount;
  final int supportedSystemsCount;
  final VoidCallback onBrowsePartsPressed;

  const SystemNeuralEngineSection({
    super.key,
    required this.supportedPartsCount,
    required this.supportedSystemsCount,
    required this.onBrowsePartsPressed,
  });

  @override
  Widget build(BuildContext context) {
    final String partsLabel = formatCountLabel(
      supportedPartsCount,
      AppStrings.partSingular,
      AppStrings.partsPlural,
    );
    final String systemsLabel = formatCountLabel(
      supportedSystemsCount,
      AppStrings.systemSingular,
      AppStrings.systemsPlural,
    );

    return SystemSectionBlock(
      title: AppStrings.systemSectionNeuralEngine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SystemTelemetryRow(
            label: AppStrings.systemRuntimeLabel,
            value: AppStrings.systemRuntimeValue,
          ),
          const SystemSectionDivider(),
          const SystemTelemetryRow(
            label: AppStrings.systemInputTensorLabel,
            value: AppStrings.systemInputTensorValue,
          ),
          const SystemSectionDivider(),
          SystemTelemetryRow(
            label: AppStrings.systemCatalogLabel,
            value: '$partsLabel${AppStrings.loggedSeparator}$systemsLabel',
            valueColor: ColorsManager.accentAmber,
          ),
          const SystemSectionDivider(),
          _BrowseCatalogRow(onPressed: onBrowsePartsPressed),
        ],
      ),
    );
  }
}

class _BrowseCatalogRow extends StatelessWidget {
  final VoidCallback onPressed;

  const _BrowseCatalogRow({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onPressed();
          },
          overlayColor: WidgetStatePropertyAll(
            ColorsManager.accentAmber.withValues(alpha: 0.12),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(48, 52.h)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      AppStrings.systemBrowseSupportedParts,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.font12AccentAmberInterTightSemiBold,
                    ),
                  ),
                  horizontalSpace(12),
                  Text(
                    AppStrings.rightArrow,
                    semanticsLabel: '',
                    style: TextStyles.font12AccentAmberJetBrainsMonoRegular,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
