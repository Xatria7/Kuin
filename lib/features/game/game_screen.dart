import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/audio/audio_settings.dart';
import '../../core/constants/anim_durations.dart';
import '../../core/constants/game_config.dart';
import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/question.dart';
import '../../data/repositories/question_repository.dart';
import '../../shared/widgets/audio_settings_sheet.dart';
import '../../shared/widgets/kuin_button.dart';
import '../../shared/widgets/lozenge_box.dart';
import '../../shared/widgets/stage_background.dart';
import 'game_controller.dart';
import 'game_state.dart';
import 'widgets/answer_option.dart';
import 'widgets/intro_countdown.dart';
import 'widgets/lifeline_button.dart';
import 'widgets/phone_dialog.dart';
import 'widgets/score_ladder.dart';
import 'widgets/timer_ring.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, required this.seed});

  final int seed;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with WidgetsBindingObserver {
  GameArgs get _args => GameArgs(widget.seed);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(audioServiceProvider).playBgm(BgmTrack.game));
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Aplikasi ke background → jeda otomatis; lanjut hanya lewat tombol.
    if (state != AppLifecycleState.resumed &&
        ref.read(questionBankProvider).hasValue) {
      ref.read(gameControllerProvider(_args).notifier).pause();
    }
  }

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(Strings.exitTitle),
        content: const Text(Strings.exitBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(Strings.exitStay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              Strings.exitLeave,
              style: TextStyle(color: ctx.palette.wrong),
            ),
          ),
        ],
      ),
    );
    if (leave == true && mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final bank = ref.watch(questionBankProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        body: StageBackground(
          child: SafeArea(
            child: bank.when(
              data: (_) => _GameBody(args: _args, onExit: _confirmExit),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorView(message: '$e'),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: context.palette.wrong),
            const SizedBox(height: 12),
            Text(Strings.errorTitle, style: AppTextStyles.title(context)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body(context),
            ),
            const SizedBox(height: 20),
            KuinButton(
              label: Strings.backHome,
              onPressed: () => context.go('/'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameBody extends ConsumerWidget {
  const _GameBody({required this.args, required this.onExit});

  final GameArgs args;
  final Future<void> Function() onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = gameControllerProvider(args);
    final ctrl = ref.read(provider.notifier);

    ref.listen(provider.select((s) => s.phase), (prev, next) {
      if (next == GamePhase.phoneCall) {
        final message = ref.read(provider).phoneMessage ?? '';
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => PhoneDialog(message: message),
        ).then((_) => ctrl.closePhone());
      } else if (next == GamePhase.finished) {
        context.go('/result');
      }
    });

    final s = ref.watch(provider);

    if (s.phase == GamePhase.error) {
      return _ErrorView(message: s.errorMessage ?? Strings.errorInsufficient);
    }
    if (s.phase == GamePhase.intro) {
      return IntroCountdown(onDone: ctrl.begin);
    }
    if (s.phase == GamePhase.finished) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        Column(
          children: [
            _TopBar(state: s, onExit: onExit),
            ScoreLadder(answers: s.answers, currentLevel: s.level),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _QuestionArea(args: args, state: s, ctrl: ctrl),
              ),
            ),
            _BottomBar(state: s, ctrl: ctrl),
          ],
        ),
        if (s.phase == GamePhase.paused) _PausedOverlay(onResume: ctrl.resume),
      ],
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.state, required this.onExit});

  final GameState state;
  final Future<void> Function() onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final audio = ref.watch(audioSettingsProvider);
    final muted = !audio.musicEnabled && !audio.sfxEnabled;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: Strings.exitLeave,
            icon: const Icon(Icons.close),
            onPressed: onExit,
          ),
          Expanded(
            child: Text(
              Strings.levelLabel(state.level, GameConfig.totalLevels),
              style: AppTextStyles.title(context),
            ),
          ),
          Text(
            Strings.scoreLabel(state.scorePercent),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: p.accentBrass,
            ),
          ),
          IconButton(
            tooltip: Strings.audioTooltip,
            icon: Icon(
              muted ? Icons.volume_off : Icons.volume_up,
              color: p.textSecondary,
            ),
            onPressed: () => showAudioSettingsSheet(context),
          ),
        ],
      ),
    );
  }
}

class _QuestionArea extends ConsumerWidget {
  const _QuestionArea({
    required this.args,
    required this.state,
    required this.ctrl,
  });

  final GameArgs args;
  final GameState state;
  final GameController ctrl;

  static const _letters = ['A', 'B', 'C', 'D'];

  AnswerOptionState _optionState(int i) {
    final q = state.currentQuestion;
    if (state.removed.contains(i)) return AnswerOptionState.removed;
    if (state.phase == GamePhase.revealing) {
      final record = state.currentRecord;
      if (i == q.correctIndex) return AnswerOptionState.correct;
      if (record?.selectedIndex == i) return AnswerOptionState.wrong;
      return AnswerOptionState.idle;
    }
    if (state.selectedIndex == i) {
      return state.phase == GamePhase.locked
          ? AnswerOptionState.locked
          : AnswerOptionState.selected;
    }
    return AnswerOptionState.idle;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final q = state.currentQuestion;
    final options = q.options;

    return Column(
      children: [
        const SizedBox(height: 4),
        Consumer(
          builder: (context, ref, _) => TimerRing(
            seconds: ref.watch(remainingSecondsProvider(args)),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${Strings.categoryPrefix}: ${_categoryLabel(q.source.category)}',
          style: AppTextStyles.label(context),
        ),
        const SizedBox(height: 8),
        LozengeBox(
          fillColor: p.bgSurface,
          borderColor: p.brandPrimary,
          minHeight: 88,
          child: Text(
            q.source.text,
            textAlign: TextAlign.center,
            style: AppTextStyles.question(context),
          ),
        )
            .animate(key: ValueKey('q${state.level}'))
            .fadeIn(duration: AnimDurations.questionSlide)
            .slideY(begin: 0.15, end: 0, duration: AnimDurations.questionSlide),
        const SizedBox(height: 16),
        for (var i = 0; i < options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AnswerOption(
              letter: _letters[i],
              text: options[i],
              state: _optionState(i),
              blinkCorrect: state.phase == GamePhase.revealing &&
                  i == q.correctIndex &&
                  state.currentRecord?.outcome != AnswerOutcome.correct,
              onTap: state.canUseLifeline && !state.removed.contains(i)
                  ? () => ctrl.selectOption(i)
                  : null,
            )
                .animate(
                  key: ValueKey('o${state.level}-$i'),
                  delay: AnimDurations.optionStagger * i,
                )
                .fadeIn(duration: AnimDurations.questionSlide)
                .slideX(
                  begin: i.isEven ? -0.08 : 0.08,
                  end: 0,
                  duration: AnimDurations.questionSlide,
                ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  String _categoryLabel(Category c) => switch (c) {
        Category.sejarah => 'SEJARAH & PROFIL',
        Category.fakultas => 'FAKULTAS & JURUSAN',
        Category.lokasi => 'LOKASI & GEDUNG',
        Category.kemahasiswaan => 'KEHIDUPAN MAHASISWA',
        Category.keislaman => 'KEISLAMAN UMUM',
        Category.sunda => 'BUDAYA SUNDA/BANDUNG',
      };
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.state, required this.ctrl});

  final GameState state;
  final GameController ctrl;

  @override
  Widget build(BuildContext context) {
    final canUse = state.canUseLifeline;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LifelineButton(
                label: Strings.fiftyFifty,
                icon: Icons.percent,
                used: state.fiftyUsed,
                onTap: canUse ? ctrl.useFiftyFifty : null,
              ),
              const SizedBox(width: 28),
              LifelineButton(
                label: Strings.phone,
                icon: Icons.phone,
                used: state.phoneUsed,
                onTap: canUse
                    ? () async {
                        final contact = await showPhoneContactPicker(context);
                        if (contact != null) ctrl.usePhone(contact);
                      }
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          _action(context),
        ],
      ),
    );
  }

  Widget _action(BuildContext context) {
    switch (state.phase) {
      case GamePhase.selected:
        final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        return KuinButton(
          label: Strings.finalAnswer,
          style: KuinButtonStyle.gold,
          icon: Icons.lock,
          onPressed: () => ctrl.lockAnswer(reducedMotion: reduced),
        ).animate(key: const ValueKey('final')).scaleXY(
              begin: 0.9,
              end: 1,
              duration: AnimDurations.select,
              curve: Curves.easeOutBack,
            );
      case GamePhase.revealing:
        return _RevealBar(state: state, onNext: ctrl.next);
      default:
        return const SizedBox(height: 52);
    }
  }
}

class _RevealBar extends StatelessWidget {
  const _RevealBar({required this.state, required this.onNext});

  final GameState state;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final record = state.currentRecord!;
    final (String text, Color color, IconData icon) = switch (record.outcome) {
      AnswerOutcome.correct => (Strings.correct, p.correct, Icons.check_circle),
      AnswerOutcome.wrong => (Strings.wrong, p.wrong, Icons.cancel),
      AnswerOutcome.timeout => (Strings.timeUp, p.wrong, Icons.timer_off),
    };
    final last = state.levelIndex >= GameConfig.totalLevels - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: color,
              ),
            ),
            if (record.pointsEarned > 0) ...[
              const SizedBox(width: 10),
              Text(
                Strings.pointsGained(record.pointsEarned),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: p.accentBrass,
                ),
              )
                  .animate(key: ValueKey('pts-${state.level}'))
                  .slideY(
                    begin: 0.8,
                    end: -0.15,
                    duration: 600.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 250.ms),
            ],
          ],
        ),
        const SizedBox(height: 6),
        KuinButton(
          label: last ? Strings.seeResult : Strings.next,
          icon: Icons.arrow_forward,
          onPressed: onNext,
        ),
      ],
    );
  }
}

class _PausedOverlay extends StatelessWidget {
  const _PausedOverlay({required this.onResume});

  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Positioned.fill(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            color: p.bgGround.withValues(alpha: 0.94),
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pause_circle, size: 72, color: p.brandPrimary),
                const SizedBox(height: 12),
                Text(Strings.paused, style: AppTextStyles.title(context)),
                const SizedBox(height: 6),
                Text(
                  Strings.pausedDesc,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(context),
                ),
                const SizedBox(height: 24),
                KuinButton(
                  label: Strings.resume,
                  icon: Icons.play_arrow,
                  onPressed: onResume,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
