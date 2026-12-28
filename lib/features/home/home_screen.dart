import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/audio/audio_settings.dart';
import '../../core/constants/game_config.dart';
import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../shared/widgets/audio_settings_sheet.dart';
import '../../shared/widgets/kuin_button.dart';
import '../../shared/widgets/stage_background.dart';
import '../duel/duel_controller.dart';
import '../game/game_controller.dart';
import '../profile/profile_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(audioServiceProvider).playBgm(BgmTrack.menu));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mode = ref.watch(themeModeProvider);
    final isDark = mode == ThemeMode.dark;
    final audio = ref.watch(audioSettingsProvider);
    final muted = !audio.musicEnabled && !audio.sfxEnabled;

    return Scaffold(
      body: StageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: p.brandPrimarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.school_outlined,
                                  size: 18, color: p.brandPrimary),
                              const SizedBox(width: 8),
                              Text(
                                Strings.homeBadge,
                                style: AppTextStyles.label(context),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: Strings.audioTooltip,
                              onPressed: () => showAudioSettingsSheet(context),
                              icon: Icon(
                                muted ? Icons.volume_off : Icons.volume_up,
                                color: p.textSecondary,
                              ),
                            ),
                            IconButton(
                              tooltip: Strings.themeToggleTooltip,
                              onPressed: () => ref
                                  .read(themeModeProvider.notifier)
                                  .toggle(),
                              icon: Icon(
                                isDark ? Icons.light_mode : Icons.dark_mode,
                                color: p.accentBrass,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Pengaturan',
                              onPressed: () => context.push('/settings'),
                              icon: Icon(
                                Icons.settings_outlined,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    RichText(
                      text: TextSpan(
                        style: AppTextStyles.display(context, size: 60),
                        children: [
                          const TextSpan(text: Strings.appName),
                          TextSpan(
                            text: '.',
                            style: TextStyle(color: p.accentBrass),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(Strings.appTagline,
                        style: AppTextStyles.title(context)),
                    const SizedBox(height: 10),
                    Text(
                      Strings.homeDescription,
                      style: AppTextStyles.body(context),
                    ),
                    const SizedBox(height: 28),
                    KuinButton(
                      label: Strings.playSolo,
                      icon: Icons.play_arrow_rounded,
                      onPressed: () async {
                        // Pastikan tidak sedang dalam mode duel.
                        ref.read(duelControllerProvider.notifier).resetDuel();
                        // Muat riwayat soal dilihat untuk prioritas soal baru.
                        final profile = ref.read(activeProfileProvider);
                        if (profile != null) {
                          final seen = await ref
                              .read(sessionRepositoryProvider)
                              .getSeenQuestionIds(profile.id);
                          ref.read(seenQuestionIdsProvider.notifier).state =
                              seen;
                        } else {
                          ref.read(seenQuestionIdsProvider.notifier).state =
                              const {};
                        }
                        if (!context.mounted) return;
                        // Seed dibuat di lapisan UI; domain tetap deterministik.
                        final seed = Random().nextInt(1 << 31);
                        context.go('/play/$seed');
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              foregroundColor: p.textPrimary,
                              side: BorderSide(color: p.borderSubtle),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => context.push('/duel/setup'),
                            icon: const Icon(Icons.sports_kabaddi, size: 20),
                            label: const Text('Tantang Teman',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              foregroundColor: p.textPrimary,
                              side: BorderSide(color: p.borderSubtle),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => context.push('/achievements'),
                            icon: const Icon(Icons.military_tech, size: 20),
                            label: const Text('Lencana',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              foregroundColor: p.textPrimary,
                              side: BorderSide(color: p.borderSubtle),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => context.push('/leaderboard'),
                            icon: const Icon(Icons.leaderboard_outlined,
                                size: 20),
                            label: const Text('Peringkat',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              foregroundColor: p.textPrimary,
                              side: BorderSide(color: p.borderSubtle),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => context.push('/stats'),
                            icon: const Icon(Icons.bar_chart_rounded, size: 20),
                            label: const Text('Statistik',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    _HowToPlay(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HowToPlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Strings.howToPlayTitle, style: AppTextStyles.title(context)),
          const SizedBox(height: 10),
          for (final line in Strings.howToPlay)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 18, color: p.brandPrimary),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(line, style: AppTextStyles.body(context))),
                ],
              ),
            ),
          Text(
            '${GameConfig.totalLevels} level · ${GameConfig.questionSeconds} dtk/soal',
            style: AppTextStyles.label(context),
          ),
        ],
      ),
    );
  }
}
