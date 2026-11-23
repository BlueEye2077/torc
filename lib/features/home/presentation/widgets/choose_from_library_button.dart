import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/helpers/spacing.dart';
import 'package:torc/core/theming/text_styles.dart';

class ChooseFromLibraryButton extends StatefulWidget {
  final VoidCallback onPressed;

  const ChooseFromLibraryButton({super.key, required this.onPressed});

  @override
  State<ChooseFromLibraryButton> createState() =>
      _ChooseFromLibraryButtonState();
}

class _ChooseFromLibraryButtonState extends State<ChooseFromLibraryButton> {
  bool _isPressed = false;
  Timer? _releaseTimer;

  @override
  void dispose() {
    _releaseTimer?.cancel();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    _releaseTimer?.cancel();
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    HapticFeedback.lightImpact();
    widget.onPressed();
    if (!mounted) return;
    _releaseTimer?.cancel();
    _releaseTimer = Timer(const Duration(milliseconds: 90), () {
      if (!mounted) return;
      setState(() => _isPressed = false);
    });
  }

  void _handleTapCancel() {
    _releaseTimer?.cancel();
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          child: AnimatedOpacity(
            opacity: _isPressed ? 0.5 : 1.0,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.uploadArrow,
                  style: TextStyles.font14GreyJetBrainsMonoRegular,
                ),
                horizontalSpace(8),
                Text(
                  AppStrings.chooseFromLibrary,
                  style: TextStyles.font11LightWhiteJetBrainsMonoRegular,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
