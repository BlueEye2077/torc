import 'package:material_ui/material_ui.dart';
import 'package:torc/core/constants/app_strings.dart';
import 'package:torc/core/helpers/spacing.dart';
import 'package:torc/core/theming/colors_manager.dart';
import 'package:torc/core/theming/text_styles.dart';

class ReadyStatusBadge extends StatefulWidget {
  final String label;
  final Color color;
  final TextStyle? textStyle;

  const ReadyStatusBadge({
    super.key,
    this.label = AppStrings.statusReady,
    this.color = ColorsManager.accentAmber,
    this.textStyle,
  });

  @override
  State<ReadyStatusBadge> createState() => _ReadyStatusBadgeState();
}

class _ReadyStatusBadgeState extends State<ReadyStatusBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(
      begin: 0.45,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeInOut)).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: _pulseAnimation,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              boxShadow: [BoxShadow(color: widget.color, blurRadius: 6)],
              shape: BoxShape.circle,
              color: widget.color,
            ),
          ),
        ),
        horizontalSpace(8),
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                widget.textStyle ?? TextStyles.font10GreyJetBrainsMonoTracking22,
          ),
        ),
      ],
    );
  }
}
