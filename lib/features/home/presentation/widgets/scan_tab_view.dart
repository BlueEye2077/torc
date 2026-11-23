import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/helpers/spacing.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/features/home/presentation/widgets/capture_shutter_button.dart';
import 'package:torc/features/home/presentation/widgets/choose_from_library_button.dart';
import 'package:torc/features/home/presentation/widgets/ready_status_badge.dart';
import 'package:torc/features/home/presentation/widgets/subtle_grid_background.dart';
import 'package:torc/features/home/presentation/widgets/torc_brand_wordmark.dart';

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
