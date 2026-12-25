import 'dart:ui';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/colors_manager.dart';

final Color _barrierColor = ColorsManager.backgroundPrimary.withValues(
  alpha: 0.65,
);
final Animatable<Offset> _slideTween = Tween<Offset>(
  begin: const Offset(0, 1),
  end: Offset.zero,
).chain(CurveTween(curve: Curves.easeOutCubic));

Future<T?> showTorcBottomSheetDialog<T>(
  BuildContext context, {
  required String barrierLabel,
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: _barrierColor,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
    transitionBuilder: (_, animation, _, child) {
      return Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            // Animates the blur sigma smoothly without FadeTransition's saveLayer snap.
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

class TorcBottomSheetFrame extends StatelessWidget {
  final Color accentColor;
  final Widget child;

  const TorcBottomSheetFrame({
    super.key,
    required this.accentColor,
    required this.child,
  });

  static final Color _topBorderColor = ColorsManager.textPrimary.withValues(
    alpha: 0.18,
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Material(
            color: Colors.transparent,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ColorsManager.surface,
                border: Border(
                  top: BorderSide(color: _topBorderColor, width: 1),
                ),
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
                            colors: [
                              accentColor.withValues(alpha: 0.10),
                              accentColor.withValues(alpha: 0.0),
                            ],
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
                          child: ColoredBox(color: accentColor),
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
                              child: child,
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
      ),
    );
  }
}
