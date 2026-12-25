import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../entities/analysis_result_entity.dart';
import '../helpers/spacing.dart';
import '../theming/colors_manager.dart';
import '../theming/text_styles.dart';
import 'scan_result_hero_header.dart';
import 'scan_result_specs_grid.dart';
import 'torc_outlined_button.dart';

class ScanResultView extends StatelessWidget {
  final AnalysisResultEntity result;
  final VoidCallback onSearchPartPressed;
  final VoidCallback onSecondaryActionPressed;
  final VoidCallback? onSaveToLibraryPressed;
  final bool isSavingToLibrary;
  final bool isSavedToLibrary;
  final Object? heroTag;
  final String secondaryActionLabel;
  final String? tertiaryActionLabel;
  final VoidCallback? onTertiaryActionPressed;
  final bool useBottomSafeArea;

  const ScanResultView({
    super.key,
    required this.result,
    required this.onSearchPartPressed,
    required this.onSecondaryActionPressed,
    this.onSaveToLibraryPressed,
    this.isSavingToLibrary = false,
    this.isSavedToLibrary = false,
    this.heroTag,
    this.secondaryActionLabel = AppStrings.newScan,
    this.tertiaryActionLabel,
    this.onTertiaryActionPressed,
    this.useBottomSafeArea = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool showSaveButton =
        onSaveToLibraryPressed != null ||
        isSavingToLibrary ||
        isSavedToLibrary;
    final bool showTertiaryAction =
        tertiaryActionLabel != null && onTertiaryActionPressed != null;

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScanResultHeroHeader(
                imagePath: result.imagePath,
                heroTag: heroTag,
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: useBottomSafeArea,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          result.system,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.font10GreyJetBrainsMonoTracking22,
                        ),
                        verticalSpace(8),
                        Text(
                          result.displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.font36WhiteInterTightSemiBold,
                        ),
                        verticalSpace(20),
                        ScanResultSpecsGrid(
                          confidence: result.confidence,
                          catalogCode: result.catalogCode,
                          specs: result.specs,
                        ),
                        verticalSpace(16),
                        const Spacer(),
                        TorcOutlinedButton(
                          label: AppStrings.searchThisPart,
                          trailingSymbol: AppStrings.rightArrow,
                          onPressed: onSearchPartPressed,
                        ),
                        if (showSaveButton) ...[
                          verticalSpace(10),
                          TorcOutlinedButton(
                            label: isSavedToLibrary
                                ? AppStrings.savedToLibrary
                                : isSavingToLibrary
                                ? AppStrings.savingToLibrary
                                : AppStrings.saveToLibrary,
                            accentColor: ColorsManager.textPrimary,
                            onPressed: (isSavedToLibrary || isSavingToLibrary)
                                ? null
                                : onSaveToLibraryPressed,
                          ),
                        ],
                        verticalSpace(8),
                        if (showTertiaryAction)
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _SecondaryActionButton(
                                label: secondaryActionLabel,
                                onPressed: onSecondaryActionPressed,
                              ),
                              Text(
                                AppStrings.loggedSeparator.trim(),
                                semanticsLabel: '',
                                style:
                                    TextStyles.font11GreyJetBrainsMonoTracking198,
                              ),
                              _SecondaryActionButton(
                                label: tertiaryActionLabel!,
                                onPressed: onTertiaryActionPressed!,
                              ),
                            ],
                          )
                        else
                          Center(
                            child: _SecondaryActionButton(
                              label: secondaryActionLabel,
                              onPressed: onSecondaryActionPressed,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _SecondaryActionButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Center(
              widthFactor: 1.0,
              child: Text(
                label,
                style: TextStyles.font11GreyJetBrainsMonoTracking198,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
