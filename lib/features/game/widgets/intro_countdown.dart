import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/anim_durations.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Layar intro sesi: "Siap jadi UIN Sejati?" + hitung mundur 3-2-1.
class IntroCountdown extends StatefulWidget {
  const IntroCountdown({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroCountdown> createState() => _IntroCountdownState();
}

class _IntroCountdownState extends State<IntroCountdown> {
  int _count = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(AnimDurations.introTick, (t) {
      if (_count <= 1) {
        t.cancel();
        setState(() => _count = 0);
        widget.onDone();
      } else {
        setState(() => _count--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Strings.introTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.display(context, size: 28),
          ),
          const SizedBox(height: 24),
          Text(
            _count > 0 ? '$_count' : Strings.introGo,
            key: ValueKey(_count),
            style: TextStyle(
              fontSize: _count > 0 ? 88 : 28,
              fontWeight: FontWeight.w800,
              color: p.accentBrass,
            ),
          ).animate(key: ValueKey(_count)).scaleXY(
                begin: 1.4,
                end: 1,
                duration: 400.ms,
                curve: Curves.easeOutBack,
              ),
        ],
      ),
    );
  }
}
