import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/constants/achievements.dart';
import '../../core/constants/anim_durations.dart';
import '../../core/constants/game_config.dart';
import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/achievement.dart';
import '../../data/models/game_session.dart';
import '../../data/models/question.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../domain/scoring.dart';
import '../../shared/widgets/kuin_button.dart';
import '../../shared/widgets/percent_counter.dart';
import '../../shared/widgets/stage_background.dart';
import '../duel/duel_controller.dart';
import '../duel/duel_state.dart';
import '../game/game_controller.dart';
import '../profile/profile_provider.dart';
import '../share/share_helper.dart';
import '../share/widgets/share_card_widget.dart';
import 'widgets/confetti_overlay.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  final GlobalKey _shareCardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final duelState = ref.read(duelControllerProvider);
      final session = ref.read(lastSessionProvider);

      if (duelState != null && session != null) {
        if (duelState.phase == DuelPhase.player1Playing) {
          ref.read(duelControllerProvider.notifier).completePlayer1(session);
          context.go('/duel/handover');
          return;
        } else if (duelState.phase == DuelPhase.player2Playing) {
          ref.read(duelControllerProvider.notifier).completePlayer2(session);
          final updatedDuel = ref.read(duelControllerProvider);
          final activeProfile = ref.read(activeProfileProvider);
          if (updatedDuel != null &&
              activeProfile != null &&
              updatedDuel.winnerName == updatedDuel.player1Name) {
            unawaited(ref
                .read(achievementRepositoryProvider)
                .unlockAchievements(
                  activeProfile.id,
                  const [AchievementId.duelWin],
                ));
          }
          context.go('/duel/compare');
          return;
        }
      }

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
    final newlyUnlocked = ref.watch(newlyUnlockedAchievementsProvider);

    return Scaffold(
      body: StageBackground(
        child: Stack(
          children: [
            // Offstage RepaintBoundary for generating PNG Card Image
            Offstage(
              offstage: true,
              child: SingleChildScrollView(
                child: ShareCardWidget(
                  repaintKey: _shareCardKey,
                  session: session,
                  playerName:
                      ref.read(activeProfileProvider)?.name ?? 'Mahasiswa',
                ),
              ),
            ),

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
                        if (newlyUnlocked.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _UnlockedBanner(ids: newlyUnlocked),
                        ],
                        const SizedBox(height: 24),

                        // Share Button
                        KuinButton(
                          label: Strings.shareResult,
                          icon: Icons.share,
                          style: KuinButtonStyle.gold,
                          onPressed: () {
                            final profile = ref.read(activeProfileProvider);
                            ShareHelper.shareResultCard(
                              repaintKey: _shareCardKey,
                              session: session,
                              playerName: profile?.name ?? 'Mahasiswa',
                            );
                          },
                        ),
                        const SizedBox(height: 10),

                        KuinButton(
                          label: Strings.seeReview,
                          icon: Icons.menu_book,
                          style: KuinButtonStyle.outline,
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
    final correct = session.countOf(AnswerOutcome.correct);
    final wrong = session.countOf(AnswerOutcome.wrong);
    final timeout = session.countOf(AnswerOutcome.timeout);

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
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'Benar',
                value: '$correct',
                color: p.correct,
                icon: Icons.check_circle_outline,
              ),
              _StatItem(
                label: 'Salah',
                value: '$wrong',
                color: p.wrong,
                icon: Icons.cancel_outlined,
              ),
              _StatItem(
                label: 'Waktu Habis',
                value: '$timeout',
                color: p.textSecondary,
                icon: Icons.timer_off_outlined,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: p.borderSubtle, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Waktu: ${(session.totalTimeMs / 1000).toStringAsFixed(1)}s',
                style: AppTextStyles.body(context),
              ),
              Text(
                'Bantuan: ${session.lifelinesUsed}/2',
                style: AppTextStyles.body(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnlockedBanner extends StatelessWidget {
  const _UnlockedBanner({required this.ids});

  final List<AchievementId> ids;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.accentBrassSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.accentBrass, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.military_tech, color: p.accentBrass, size: 22),
              const SizedBox(width: 8),
              Text(
                'Lencana Baru Terbuka!',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: p.accentBrass,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ids.map((id) {
              final info = allAchievements[id];
              return Chip(
                backgroundColor: p.bgSurface,
                side: BorderSide(color: p.accentBrass),
                label: Text(
                  info?.title ?? id.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.title(context).copyWith(color: color)),
        Text(label, style: AppTextStyles.label(context)),
      ],
    );
  }
}
