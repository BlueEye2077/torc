import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/text_styles.dart';
import '../../../../core/widgets/ready_status_badge.dart';
import 'capture_shutter_button.dart';
import 'choose_from_library_button.dart';
import 'subtle_grid_background.dart';
import 'torc_brand_wordmark.dart';

class ScanTabView extends StatelessWidget {
  final VoidCallback onCapturePressed;
  final VoidCallback onChooseFromLibraryPressed;

  const ScanTabView({
    super.key,
    required this.onCapturePressed,
    required this.onChooseFromLibraryPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: SubtleGridBackground()),
        SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      verticalSpace(24),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: ReadyStatusBadge(),
                      ),
                      verticalSpace(16),
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const TorcBrandWordmark(),
                              verticalSpace(32),
                              CaptureShutterButton(onPressed: onCapturePressed),
                              verticalSpace(12),
                              Text(
                                AppStrings.capture,
                                style: TextStyles
                                    .font10GreyJetBrainsMonoTracking22,
                              ),
                              verticalSpace(12),
                              ChooseFromLibraryButton(
                                onPressed: onChooseFromLibraryPressed,
                              ),
                            ],
                          ),
                        ),
                      ),
                      verticalSpace(16),
                      Text(
                        AppStrings.homeVersionLabel,
                        style: TextStyles.font10MutedGreyJetBrainsMonoRegular,
                      ),
                      verticalSpace(16),
                    ],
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
