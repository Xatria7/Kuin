import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/anim_durations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/lozenge_box.dart';

enum AnswerOptionState { idle, selected, locked, correct, wrong, removed }

class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
    this.blinkCorrect = false,
  });

  final String letter;
  final String text;
  final AnswerOptionState state;

  /// Jika true saat [AnswerOptionState.correct], kotak berkedip hijau 2×
  /// untuk menunjukkan jawaban benar setelah pemain salah atau waktu habis.
  final bool blinkCorrect;

  /// null = tidak bisa diketuk.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final disableAnim = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final (Color fill, Color border, Color fg, Color letterColor, double bw) =
        switch (state) {
      AnswerOptionState.idle || AnswerOptionState.removed => (
          p.bgSurface,
          p.borderSubtle,
          p.textPrimary,
          p.accentBrass,
          2.0
        ),
      AnswerOptionState.selected => (
          p.bgSurface,
          p.locked,
          p.textPrimary,
          p.accentBrass,
          3.5
        ),
      AnswerOptionState.locked => (
          p.locked,
          p.locked,
          p.onLocked,
          p.onLocked,
          2.0
        ),
      AnswerOptionState.correct => (
          p.correct,
          p.correct,
          p.onPrimary,
          p.onPrimary,
          2.0
        ),
      AnswerOptionState.wrong => (
          p.wrong,
          p.wrong,
          p.onPrimary,
          p.onPrimary,
          2.0
        ),
    };

    final icon = switch (state) {
      AnswerOptionState.correct => Icons.check_circle,
      AnswerOptionState.wrong => Icons.cancel,
      _ => null,
    };

    Widget content = LozengeBox(
      fillColor: fill,
      borderColor: border,
      borderWidth: bw,
      child: Row(
        children: [
          Text(
            '$letter:',
            style: AppTextStyles.answer(context).copyWith(
              color: letterColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.answer(context).copyWith(color: fg),
            ),
          ),
          if (icon != null) Icon(icon, color: fg, size: 22),
        ],
      ),
    );

    if (state == AnswerOptionState.removed) {
      // 50:50: pudar dan menyusut.
      content = AnimatedOpacity(
        opacity: 0.22,
        duration: disableAnim ? Duration.zero : AnimDurations.fiftyFiftyShrink,
        child: AnimatedScale(
          scale: 0.94,
          duration:
              disableAnim ? Duration.zero : AnimDurations.fiftyFiftyShrink,
          curve: Curves.easeOut,
          child: content,
        ),
      );
    } else if (state == AnswerOptionState.locked && !disableAnim) {
      // Jeda dramatis: kotak berkedip pelan (glow pulse).
      content = content
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .fade(begin: 0.70, end: 1.0, duration: 480.ms)
          .scaleXY(begin: 0.985, end: 1.015, duration: 480.ms);
    } else if (state == AnswerOptionState.correct && !disableAnim) {
      if (blinkCorrect) {
        // Setelah salah / waktu habis: jawaban benar berkedip hijau 2×.
        content = content
            .animate(key: ValueKey('blink-$letter'))
            .fade(begin: 0.35, end: 1.0, duration: 240.ms)
            .then()
            .fade(begin: 0.35, end: 1.0, duration: 240.ms);
      } else {
        content = content
            .animate(key: ValueKey('win-$letter'))
            .scaleXY(
              begin: 0.96,
              end: 1.03,
              duration: 220.ms,
              curve: Curves.easeOutBack,
            )
            .then()
            .scaleXY(begin: 1.03, end: 1.0, duration: 180.ms)
            .shimmer(
                duration: 700.ms, color: p.accentBrass.withValues(alpha: 0.35));
      }
    } else if (state == AnswerOptionState.wrong && !disableAnim) {
      // Salah: guncang ringan (shake).
      content = content
          .animate(key: ValueKey('wrong-$letter'))
          .shakeX(hz: 5, amount: 7, duration: 450.ms);
    }

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Jawaban $letter: $text',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedSize(
          duration: disableAnim ? Duration.zero : AnimDurations.select,
          child: content,
        ),
      ),
    );
  }
}
