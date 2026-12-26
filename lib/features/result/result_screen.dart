import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/constants/anim_durations.dart';
import '../../core/constants/game_config.dart';
import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/game_session.dart';
import '../../data/models/question.dart';
import '../../domain/scoring.dart';
import '../../shared/widgets/kuin_button.dart';
import '../../shared/widgets/percent_counter.dart';
import '../../shared/widgets/stage_background.dart';
import '../game/game_controller.dart';
import 'widgets/confetti_overlay.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(lastSessionProvider);
      if (session != null && session.scorePercent == 100) {
        unawaited(ref.read(audioServiceProvider).playSfx(SfxId.win));
      }
      unawaited(ref.read(audioServiceProvider).playBgm(BgmTrack.menu));
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(lastSessionProvider);

    if (session == null) {
      return Scaffold(
        body: StageBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(Strings.noSession, style: AppTextStyles.body(context)),
                const SizedBox(height: 16),
                SizedBox(
                  width: 200,
                  child: KuinButton(
                    label: Strings.backHome,
                    onPressed: () => context.go('/'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final score = session.scorePercent;
    final title = titleFor(score);

    return Scaffold(
      body: StageBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(Strings.resultYouAre,
                            style: AppTextStyles.body(context)),
                        const SizedBox(height: 4),
                        PercentCounter(target: score),
                        Text(
                          title.title,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.display(context, size: 26),
                        )
                            .animate(delay: AnimDurations.resultCount)
                            .fadeIn()
                            .scaleXY(
                                begin: 0.8, end: 1, curve: Curves.easeOutBack),
                        const SizedBox(height: 8),
                        Text(
                          title.message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(context),
                        ).animate(delay: AnimDurations.resultCount).fadeIn(),
                        const SizedBox(height: 24),
                        _Summary(session: session),
                        const SizedBox(height: 24),
                        KuinButton(
                          label: Strings.seeReview,
                          icon: Icons.menu_book,
                          style: KuinButtonStyle.gold,
                          onPressed: () => context.push('/review'),
                        ),
                        const SizedBox(height: 10),
                        KuinButton(
                          label: Strings.playAgain,
                          icon: Icons.replay,
                          onPressed: () {
                            final seed = DateTime.now().millisecondsSinceEpoch &
                                0x7FFFFFFF;
                            context.go('/play/$seed');
                          },
                        ),
                        const SizedBox(height: 10),
                        KuinButton(
                          label: Strings.backHome,
                          icon: Icons.home_outlined,
                          style: KuinButtonStyle.outline,
                          onPressed: () => context.go('/'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (score >= GameConfig.confettiThresholdPercent)
              const Positioned.fill(child: ConfettiOverlay()),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.session});

  final GameSessionResult session;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final seconds = (session.totalTimeMs / 1000).toStringAsFixed(1);
    Widget cell(String label, String value, Color color) => Expanded(
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTextStyles.body(context).copyWith(fontSize: 12),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        children: [
          Row(
            children: [
              cell(Strings.resultCorrect,
                  '${session.countOf(AnswerOutcome.correct)}', p.correct),
              cell(Strings.resultWrong,
                  '${session.countOf(AnswerOutcome.wrong)}', p.wrong),
              cell(Strings.resultTimeout,
                  '${session.countOf(AnswerOutcome.timeout)}', p.warning),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              cell(Strings.resultTotalTime, '$seconds dtk', p.textPrimary),
              cell(Strings.resultLifelines, '${session.lifelinesUsed}/2',
                  p.textPrimary),
            ],
          ),
        ],
      ),
    );
  }
}
