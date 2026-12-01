import 'dart:ui';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/helpers/spacing.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';
import 'package:torc/core/widgets/ready_status_badge.dart';
import 'package:torc/core/widgets/torc_outlined_button.dart';

class TorcErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String badgeLabel;

  const TorcErrorDialog({
    super.key,
    this.title = AppStrings.errorDialogTitle,
    required this.message,
    this.badgeLabel = AppStrings.errorBadge,
  });

  static final Color _barrierColor = ColorsManager.backgroundPrimary.withValues(
    alpha: 0.65,
  );
  static final Color _topBorderColor = ColorsManager.textPrimary.withValues(
    alpha: 0.18,
  );
  static final Color _dividerColor = ColorsManager.textPrimary.withValues(
    alpha: 0.12,
  );
  static final Color _messageAccentColor = ColorsManager.errorRed.withValues(
    alpha: 0.6,
  );
  static final List<Color> _redHaloColors = [
    ColorsManager.errorRed.withValues(alpha: 0.10),
    ColorsManager.errorRed.withValues(alpha: 0.0),
  ];
  static final Animatable<Offset> _slideTween = Tween<Offset>(
    begin: const Offset(0, 1),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  static Future<void> show(
    BuildContext context, {
    String title = AppStrings.errorDialogTitle,
    required String message,
    String badgeLabel = AppStrings.errorBadge,
  }) {
    // Let you controll 100% of how the dialog will be like
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppStrings.dismiss,
      barrierColor: _barrierColor,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, _, _) => TorcErrorDialog(
        title: title,
        message: message,
        badgeLabel: badgeLabel,
      ),
      transitionBuilder: (_, animation, _, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              // Animates the blur sigma smoothly without FadeTransition's saveLayer snap
              child: AnimatedBuilder(
                animation: animation,
                builder: (_, _) {
                  final double sigma = 6 * animation.value;
                  if (sigma <= 0.01) return const SizedBox.shrink();
                  return BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: const SizedBox.expand(),
                  );
                },
              ),
            ),
            SlideTransition(
              position: _slideTween.animate(animation),
              child: child,
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Material(
          color: Colors.transparent,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ColorsManager.surface,
              border: Border(top: BorderSide(color: _topBorderColor, width: 1)),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.topCenter,
                          radius: 1.1,
                          colors: _redHaloColors,
                        ),
                      ),
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: SizedBox(
                        width: 36.w,
                        height: 2,
                        child: const ColoredBox(color: ColorsManager.errorRed),
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              20.w,
                              20.h,
                              20.w,
                              24.h,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: ReadyStatusBadge(
                                        label: badgeLabel,
                                        color: ColorsManager.errorRed,
                                        textStyle: TextStyles
                                            .font10ErrorRedJetBrainsMonoTracking22,
                                      ),
                                    ),
                                    horizontalSpace(12),
                                    Text(
                                      AppStrings.errorCodeTag,
                                      style: TextStyles
                                          .font10MutedGreyJetBrainsMonoRegular,
                                    ),
                                  ],
                                ),
                                verticalSpace(14),
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      TextStyles.font24WhiteInterTightSemiBold,
                                ),
                                verticalSpace(16),
                                SizedBox(
                                  height: 1,
                                  child: ColoredBox(color: _dividerColor),
                                ),
                                verticalSpace(16),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      left: BorderSide(
                                        color: _messageAccentColor,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      left: 12.w,
                                      top: 2.h,
                                      bottom: 2.h,
                                    ),
                                    child: Text(
                                      message,
                                      style: TextStyles
                                          .font13LightWhiteJetBrainsMonoRegular,
                                    ),
                                  ),
                                ),
                                verticalSpace(28),
                                TorcOutlinedButton(
                                  label: AppStrings.dismiss,
                                  trailingSymbol: AppStrings.closeCross,
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
