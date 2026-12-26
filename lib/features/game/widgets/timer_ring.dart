import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/game_config.dart';
import '../../../core/theme/app_colors.dart';

/// Cincin hitung mundur 30 detik; kuning ≤ 10, merah ≤ 5 (berdenyut).
class TimerRing extends StatelessWidget {
  const TimerRing({super.key, required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = seconds <= GameConfig.dangerSeconds
        ? p.wrong
        : seconds <= GameConfig.warningSeconds
            ? p.warning
            : p.brandPrimary;

    Widget ring = SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: (seconds / GameConfig.questionSeconds).clamp(0.0, 1.0),
              strokeWidth: 7,
              color: color,
              backgroundColor: p.bgSurfaceAlt,
            ),
          ),
          Text(
            '$seconds',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );

    if (seconds <= GameConfig.dangerSeconds && seconds > 0) {
      ring = ring.animate(key: ValueKey(seconds)).scaleXY(
          begin: 1.14, end: 1, duration: 350.ms, curve: Curves.easeOut);
    }
    return Semantics(label: 'Sisa waktu $seconds detik', child: ring);
  }
}
