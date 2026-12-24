import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors_manager.dart';
import '../../../../core/widgets/torc_outlined_button.dart';
import '../utils/system_formatters.dart';
import 'system_section_block.dart';

class SystemStorageSection extends StatelessWidget {
  final int loggedScansCount;
  final int storageBytes;
  final bool isClearingLibrary;
  final VoidCallback onClearPressed;

  const SystemStorageSection({
    super.key,
    required this.loggedScansCount,
    required this.storageBytes,
    required this.isClearingLibrary,
    required this.onClearPressed,
  });

  @override
  Widget build(BuildContext context) {
    final String scansLabel = formatCountLabel(
      loggedScansCount,
      AppStrings.scanSingular,
      AppStrings.scansPlural,
    );
    final bool canClear = loggedScansCount > 0 && !isClearingLibrary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SystemSectionBlock(
          title: AppStrings.systemSectionLocalStorage,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SystemTelemetryRow(
                label: AppStrings.systemLoggedScansLabel,
                value: scansLabel,
              ),
              const SystemSectionDivider(),
              SystemTelemetryRow(
                label: AppStrings.systemDiskUsageLabel,
                value: formatStorageBytes(storageBytes),
              ),
            ],
          ),
        ),
        verticalSpace(12),
        TorcOutlinedButton(
          label: isClearingLibrary
              ? AppStrings.systemClearingLibrary
              : AppStrings.systemClearLibrary,
          trailingSymbol: isClearingLibrary ? null : AppStrings.closeCross,
          accentColor: ColorsManager.errorRed,
          onPressed: canClear ? onClearPressed : null,
        ),
      ],
    );
  }
}
