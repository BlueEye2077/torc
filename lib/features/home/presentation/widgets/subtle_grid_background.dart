import 'package:material_ui/material_ui.dart';
import 'package:torc/core/theming/colors_manager.dart';

class SubtleGridBackground extends StatelessWidget {
  const SubtleGridBackground({super.key});

  static final List<Color> _vignetteColors = [
    ColorsManager.backgroundPrimary.withValues(alpha: 0.0),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.0),
    ColorsManager.backgroundPrimary.withValues(alpha: 0.75),
    ColorsManager.backgroundPrimary,
  ];

  static final List<Color> _amberHaloColors = [
    ColorsManager.accentAmber.withValues(alpha: 0.045),
    ColorsManager.accentAmber.withValues(alpha: 0.0),
  ];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(
              painter: _SubtleGridPainter(),
              size: Size.infinite,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1,
                  colors: _vignetteColors,
                  stops: const [0.0, 0.35, 0.75, 1.0],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, 0.05),
                  radius: 0.65,
                  colors: _amberHaloColors,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubtleGridPainter extends CustomPainter {
  const _SubtleGridPainter();
  static final Paint _paint = Paint()
    ..color = ColorsManager.textPrimary.withValues(alpha: 0.06)
    ..strokeWidth = 1.0;
  static const double _gridSpacing = 40;
  @override
  void paint(Canvas canvas, Size size) {
    for (double x = 0; x <= size.width; x += _gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), _paint);
    }
    for (double y = 0; y <= size.height; y += _gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter customPainter) {
    return false;
  }
}
