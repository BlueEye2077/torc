import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/helpers/spacing.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/features/home/presentation/widgets/ready_status_badge.dart';
import 'package:torc/features/home/presentation/widgets/scanner_reticle_frame.dart';
import 'package:torc/features/home/presentation/widgets/subtle_grid_background.dart';

class ScanAnalyzingView extends StatelessWidget {
  final String imagePath;
  final VoidCallback onCancelPressed;

  const ScanAnalyzingView({
    super.key,
    required this.imagePath,
    required this.onCancelPressed,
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
                        child: ReadyStatusBadge(
                          label: AppStrings.statusAnalyzing,
                        ),
                      ),
                      verticalSpace(16),
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ScannerReticleFrame(imagePath: imagePath),
                              verticalSpace(28),
                              Text(
                                AppStrings.identifyingPart,
                                style: TextStyles.font18WhiteInterTightSemiBold,
                              ),
                              verticalSpace(8),
                              Text(
                                AppStrings.analyzingSubtitle,
                                style: TextStyles
                                    .font10MutedGreyJetBrainsMonoRegular,
                              ),
                              verticalSpace(20),
                              RepaintBoundary(
                                child: SizedBox(
                                  width: 160.w,
                                  height: 1.5,
                                  child: const LinearProgressIndicator(
                                    color: ColorsManager.accentAmber,
                                    backgroundColor: ColorsManager.surfaceAlt,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      verticalSpace(16),
                      Center(
                        child: Semantics(
                          button: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              onCancelPressed();
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20.w,
                                  vertical: 12.h,
                                ),
                                child: Center(
                                  widthFactor: 1.0,
                                  child: Text(
                                    AppStrings.cancel,
                                    style: TextStyles
                                        .font10GreyJetBrainsMonoTracking22,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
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
