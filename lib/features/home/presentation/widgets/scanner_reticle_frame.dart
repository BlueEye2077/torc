import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/colors_manager.dart';

class ScannerReticleFrame extends StatefulWidget {
  final String imagePath;

  const ScannerReticleFrame({super.key, required this.imagePath});

  @override
  State<ScannerReticleFrame> createState() => _ScannerReticleFrameState();
}

class _ScannerReticleFrameState extends State<ScannerReticleFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  late final CurvedAnimation _scanAnimation;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    // Used in [_ScanLaserPainter] to track the progress of the animation to decide the draw position
    _scanAnimation = CurvedAnimation(
      parent: _scanController,
      curve: Curves.easeInOutSine,
    );
  }

  @override
  void dispose() {
    _scanAnimation.dispose();
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double frameSize = 260.w;
    return SizedBox(
      width: frameSize,
      height: frameSize,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: ColorsManager.surface,
              border: Border.all(color: ColorsManager.surfaceAlt),
            ),
            child: Padding(
              padding: const EdgeInsets.all(1),
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.cover,
                // Prevents the image from flickring if the image changed for any reson
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: ColorsManager.backgroundPrimary.withValues(alpha: 0.22),
            ),
          ),
          IgnorePointer(
            // Isolates repaints move it to the GPU to enhance performance
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _ScanLaserPainter(progress: _scanAnimation),
              ),
            ),
          ),
          const IgnorePointer(
            child: CustomPaint(painter: _CornerReticlePainter()),
          ),
        ],
      ),
    );
  }
}

class _ScanLaserPainter extends CustomPainter {
  final Animation<double> progress;

  // [repaint] is a built-in param in the CustomPainter parent class that is called when the animation changes without rebuilding the whole widget
  _ScanLaserPainter({required this.progress}) : super(repaint: progress);

  static const double _trailHeight = 44.0;

  // Draws the main line of the laser beam
  static final Paint _beamPaint = Paint()
    ..color = ColorsManager.accentAmber
    ..strokeWidth = 1.5;

  // Draws a glow layer around the main line of the laser beam
  static final Paint _glowPaint = Paint()
    ..color = ColorsManager.accentAmber.withValues(alpha: 0.45)
    ..strokeWidth = 5.0
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

  static final List<Color> _trailColors = [
    ColorsManager.accentAmber.withValues(alpha: 0.24),
    ColorsManager.accentAmber.withValues(alpha: 0.0),
  ];

  // static to prevent the unnecessary build every frame
  static final LinearGradient _trailUpGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: _trailColors,
  );

  static final LinearGradient _trailDownGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: _trailColors,
  );

  final Paint _trailPaint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    // This [y] locate the current position of the laser beam on the screen
    // progress = .4 * height = current position
    final double y = progress.value * size.height;

    // Gets if the animation is going up or down
    final bool movingUp = progress.status == AnimationStatus.reverse;

    // Create the rectangle that responsible of drawing the gradient layer positions
    final Rect trailRect = movingUp
        ? Rect.fromLTRB(
            0,
            y,
            size.width,
            (y + _trailHeight).clamp(0.0, size.height),
          )
        : Rect.fromLTRB(
            0,
            (y - _trailHeight).clamp(0.0, size.height),
            size.width,
            y,
          );

    if (trailRect.height > 0) {
      final LinearGradient gradient = movingUp
          ? _trailUpGradient
          : _trailDownGradient;
      // Convert the gradient to a shader so we can paint it
      _trailPaint.shader = gradient.createShader(trailRect);
      canvas.drawRect(trailRect, _trailPaint);
    }

    canvas.drawLine(Offset(0, y), Offset(size.width, y), _glowPaint);
    canvas.drawLine(Offset(0, y), Offset(size.width, y), _beamPaint);
  }

  @override
  // [shouldRepaint] is called when the widget got rebulit
  bool shouldRepaint(covariant _ScanLaserPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _CornerReticlePainter extends CustomPainter {
  const _CornerReticlePainter();

  static const double _arm = 18.0;

  static final Paint _paint = Paint()
    ..color = ColorsManager.accentAmber
    ..strokeWidth = 2.0
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.square;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path path = Path()
      // Top-left
      ..moveTo(0, _arm)
      ..lineTo(0, 0)
      ..lineTo(_arm, 0)
      // Top-right
      ..moveTo(w - _arm, 0)
      ..lineTo(w, 0)
      ..lineTo(w, _arm)
      // Bottom-left
      ..moveTo(0, h - _arm)
      ..lineTo(0, h)
      ..lineTo(_arm, h)
      // Bottom-right
      ..moveTo(w - _arm, h)
      ..lineTo(w, h)
      ..lineTo(w, h - _arm);

    canvas.drawPath(path, _paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
