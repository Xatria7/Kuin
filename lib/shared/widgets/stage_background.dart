import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/anim_durations.dart';
import '../../core/theme/app_colors.dart';

/// Latar panggung: gradasi lembut + 2 spotlight bergerak pelan + pola islami tipis.
class StageBackground extends StatefulWidget {
  const StageBackground({super.key, required this.child});

  final Widget child;

  @override
  State<StageBackground> createState() => _StageBackgroundState();
}

class _StageBackgroundState extends State<StageBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AnimDurations.spotlightCycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations) {
      _controller.stop();
      _controller.value = 0.25;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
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
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.bgGround, p.bgSurfaceAlt],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _StagePainter(
                  primary: p.brandPrimary,
                  brass: p.accentBrass,
                  progress: _controller,
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  _StagePainter({
    required this.primary,
    required this.brass,
    required this.progress,
  }) : super(repaint: progress);

  final Color primary;
  final Color brass;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Pola geometris islami tipis (opasitas ~5%).
    final patternPaint = Paint()
      ..color = brass.withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const step = 64.0;
    const half = step / 2;
    for (var y = -step; y < size.height + step; y += step) {
      for (var x = -step; x < size.width + step; x += step) {
        final cx = x + half;
        final cy = y + half;
        // Belah ketupat (diamond)
        final path = Path()
          ..moveTo(cx, cy - half * 0.72)
          ..lineTo(cx + half * 0.72, cy)
          ..lineTo(cx, cy + half * 0.72)
          ..lineTo(cx - half * 0.72, cy)
          ..close();
        canvas.drawPath(path, patternPaint);

        // Persegi kecil di tengah untuk nuansa bintang 8 sudut sederhana.
        const s = half * 0.50;
        canvas.drawRect(
          Rect.fromCenter(center: Offset(cx, cy), width: s * 2, height: s * 2),
          patternPaint,
        );
      }
    }

    // 2. Dua spotlight yang berayun halus dari atas.
    final t = progress.value;
    final angle = (t - 0.5) * 0.28;
    final leftCenter = Offset(
      size.width * (0.28 + math.sin(angle * 2) * 0.14),
      -size.height * 0.06,
    );
    final rightCenter = Offset(
      size.width * (0.72 - math.sin(angle * 2) * 0.14),
      -size.height * 0.04,
    );
    final radius = size.width * 0.85;

    final leftPaint = Paint()
      ..shader = RadialGradient(
        colors: [primary.withValues(alpha: 0.15), primary.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: leftCenter, radius: radius));
    canvas.drawRect(Offset.zero & size, leftPaint);

    final rightPaint = Paint()
      ..shader = RadialGradient(
        colors: [brass.withValues(alpha: 0.10), brass.withValues(alpha: 0)],
      ).createShader(
          Rect.fromCircle(center: rightCenter, radius: radius * 0.9));
    canvas.drawRect(Offset.zero & size, rightPaint);
  }

  @override
  bool shouldRepaint(_StagePainter old) =>
      old.primary != primary || old.brass != brass;
}
