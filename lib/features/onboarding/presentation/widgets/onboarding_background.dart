import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/colors_manager.dart';

class OnboardingBackground extends StatelessWidget {
  final String background;
  final double imageOpacity;
  final List<Widget> gradientList;

  const OnboardingBackground({
    super.key,
    required this.background,
    this.imageOpacity = 1.0,
    required this.gradientList,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate the pixel width for the image based on the device's pixel ratio
    final pixelWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round();
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          background,
          fit: BoxFit.cover,
          opacity: imageOpacity < 1.0
              ? AlwaysStoppedAnimation<double>(imageOpacity)
              : null,
          cacheWidth: pixelWidth > 0 ? pixelWidth : null,
          errorBuilder: (_, _, _) =>
              const ColoredBox(color: ColorsManager.backgroundPrimary),
        ),
        ...gradientList,
      ],
    );
  }
}
