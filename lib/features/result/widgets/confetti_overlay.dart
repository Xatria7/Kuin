import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/anim_durations.dart';
import '../../../core/theme/app_colors.dart';

/// Konfeti ringan berbasis [CustomPainter] untuk skor tinggi (≥ 80%).
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AnimDurations.confettiDuration,
  );
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(2026);
    _particles = [
      for (var i = 0; i < 42; i++)
        _Particle(
          x: rng.nextDouble(),
          delay: rng.nextDouble() * 0.25,
          speed: 0.65 + rng.nextDouble() * 0.65,
          drift: (rng.nextDouble() - 0.5) * 0.22,
          size: 6 + rng.nextDouble() * 7,
          spin: (rng.nextDouble() - 0.5) * 8,
          colorSlot: i % 4,
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnim = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!disableAnim && !_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final disableAnim = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnim) return const SizedBox.shrink();

    final colors = [p.accentBrass, p.brandPrimary, p.locked, p.correct];
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ConfettiPainter(
            progress: _controller,
            particles: _particles,
            colors: colors,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.drift,
    required this.size,
    required this.spin,
    required this.colorSlot,
  });

  final double x;
  final double delay;
  final double speed;
  final double drift;
  final double size;
  final double spin;
  final int colorSlot;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.particles,
    required this.colors,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final List<_Particle> particles;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final tGlobal = progress.value;
    if (tGlobal <= 0 || tGlobal >= 1) return;

    final paint = Paint();
    for (final pt in particles) {
      final t = ((tGlobal - pt.delay) / (1 - pt.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final fade = t < 0.75 ? 1.0 : (1.0 - (t - 0.75) / 0.25);
      final px = (pt.x + pt.drift * t) * size.width;
      final py = -20 + (t * pt.speed) * (size.height + 60);

      paint.color = colors[pt.colorSlot].withValues(alpha: fade * 0.9);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(pt.spin * t);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: pt.size,
          height: pt.size * 0.55,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
