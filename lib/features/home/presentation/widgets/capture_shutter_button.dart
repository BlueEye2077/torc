import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torc/core/theming/colors_manager.dart';

/// Circular camera shutter trigger in the center of the Scan tab.
class CaptureShutterButton extends StatefulWidget {
  final VoidCallback onPressed;

  const CaptureShutterButton({super.key, required this.onPressed});

  @override
  State<CaptureShutterButton> createState() => _CaptureShutterButtonState();
}

class _CaptureShutterButtonState extends State<CaptureShutterButton> {
  static final Color _borderColor = ColorsManager.textPrimary.withValues(
    alpha: 0.8,
  );
  static final List<BoxShadow> _boxShadow = [
    BoxShadow(
      color: ColorsManager.accentAmber.withValues(alpha: 0.16),
      blurRadius: 16,
    ),
  ];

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
    HapticFeedback.mediumImpact();
    widget.onPressed();
    if (!mounted) return;
    _releaseTimer?.cancel();
    _releaseTimer = Timer(const Duration(milliseconds: 80), () {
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
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          width: 84.r,
          height: 84.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            boxShadow: _boxShadow,
            shape: BoxShape.circle,
            border: Border.all(color: _borderColor, width: 2.85),
          ),
          child: Container(
            width: 62.r,
            height: 62.r,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: ColorsManager.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
