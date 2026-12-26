import 'package:material_ui/material_ui.dart';

import '../../core/constants/anim_durations.dart';
import '../../core/theme/app_colors.dart';

/// Angka persentase yang menghitung naik dengan easing (design.md §A4).
class PercentCounter extends StatelessWidget {
  const PercentCounter({
    super.key,
    required this.target,
    this.fontSize = 84,
  });

  final int target;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final disableAnim = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: disableAnim ? target : 0, end: target),
      duration: disableAnim ? Duration.zero : AnimDurations.resultCount,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Text(
        '$value%',
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: p.accentBrass,
          height: 1.05,
        ),
      ),
    );
  }
}
