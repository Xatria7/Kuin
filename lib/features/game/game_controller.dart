import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/constants/anim_durations.dart';
import '../../core/constants/game_config.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/game_clock.dart';
import '../../data/models/achievement.dart';
import '../../data/models/game_session.dart';
import '../../data/models/question.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../domain/achievement_rules.dart';
import '../../domain/lifelines.dart' as lifelines;
import '../../domain/question_picker.dart';
import '../../domain/scoring.dart';
import '../duel/duel_controller.dart';
import '../profile/profile_provider.dart';
import 'game_state.dart';

/// Argumen satu sesi permainan.
@immutable
class GameArgs {
  const GameArgs(this.seed);

  final int seed;

  @override
  bool operator ==(Object other) => other is GameArgs && other.seed == seed;

  @override
  int get hashCode => seed.hashCode;
}

/// Pembuat jam game (bisa di-override di test).
final gameClockFactoryProvider =
    Provider<GameClock Function()>((ref) => StopwatchClock.new);

/// Tahun berjalan untuk menyaring soal kedaluwarsa (bisa di-override).
final currentYearProvider = Provider<int>((ref) => DateTime.now().year);

/// Sisa detik soal aktif. Dipisah dari [GameState] agar layar tidak
/// rebuild seluruhnya setiap detik.
final remainingSecondsProvider =
    StateProvider.autoDispose.family<int, GameArgs>(
  (ref, args) => GameConfig.questionSeconds,
);

/// Hasil sesi terakhir yang selesai (untuk layar Hasil & Pembahasan).
final lastSessionProvider = StateProvider<GameSessionResult?>((ref) => null);

/// Daftar lencana yang baru terbuka pada sesi terakhir.
final newlyUnlockedAchievementsProvider =
    StateProvider<List<AchievementId>>((ref) => const []);

/// Daftar ID soal yang baru dilihat (diisi sebelum navigasi ke mode solo).
final seenQuestionIdsProvider = StateProvider<Set<String>>((ref) => const {});

final gameControllerProvider = NotifierProvider.autoDispose
    .family<GameController, GameState, GameArgs>(GameController.new);

class GameController extends AutoDisposeFamilyNotifier<GameState, GameArgs> {
  late final GameClock _clock;
  late final Random _lifelineRng;
  Timer? _ticker;
  Timer? _phaseTimer;

  @override
  GameState build(GameArgs arg) {
    _clock = ref.read(gameClockFactoryProvider)();
    _lifelineRng = Random(arg.seed ^ 0x5EED);
    ref.onDispose(_cancelTimers);

    final bank = ref.read(questionBankProvider).requireValue;
    final isDuel = ref.read(duelControllerProvider) != null;
    final seenIds = isDuel ? const <String>{} : ref.read(seenQuestionIdsProvider);
    try {
      final questions = pickQuestions(
        bank: bank,
        seed: arg.seed,
        recentlySeenIds: seenIds,
        onlyVerified: GameConfig.requireVerifiedQuestions,
        currentYear: ref.read(currentYearProvider),
      );
      return GameState(phase: GamePhase.intro, questions: questions);
    } on InsufficientQuestionsException {
      return const GameState.error(Strings.errorInsufficient);
    }
  }

  // ---------------------------------------------------------------- alur

  /// Dipanggil setelah hitung mundur 3-2-1 selesai.
  void begin() {
    if (state.phase != GamePhase.intro) return;
    _present();
  }

  void _present() {
    state = state.copyWith(phase: GamePhase.presenting);
    _setRemaining(GameConfig.questionSeconds);
    _phaseTimer?.cancel();
    _phaseTimer = Timer(AnimDurations.questionPresent, startAnswering);
  }

  /// Timer dimulai setelah animasi soal selesai.
  @visibleForTesting
  void startAnswering() {
    if (state.phase != GamePhase.presenting) return;
    _clock.reset();
    state = state.copyWith(phase: GamePhase.answering);
    _startClock();
  }

  void selectOption(int index) {
    if (!state.canUseLifeline) return;
    if (state.removed.contains(index)) return;
    state = state.copyWith(phase: GamePhase.selected, selectedIndex: index);
  }

  /// "Jawaban Final!" → kunci → jeda dramatis → ungkap.
  void lockAnswer({bool reducedMotion = false}) {
    if (state.phase != GamePhase.selected) return;
    _stopClock();
    state = state.copyWith(phase: GamePhase.locked);
    unawaited(ref.read(audioServiceProvider).setDucked(true));
    unawaited(ref.read(audioServiceProvider).playSfx(SfxId.lock));
    _phaseTimer?.cancel();
    _phaseTimer = Timer(
      Duration(
        milliseconds: reducedMotion
            ? GameConfig.reducedDramaticPauseMs
            : GameConfig.dramaticPauseMs,
      ),
      revealAnswer,
    );
  }

  @visibleForTesting
  void revealAnswer() {
    if (state.phase != GamePhase.locked) return;
    final selected = state.selectedIndex!;
    final outcome = selected == state.currentQuestion.correctIndex
        ? AnswerOutcome.correct
        : AnswerOutcome.wrong;
    unawaited(ref.read(audioServiceProvider).setDucked(false));
    unawaited(
      ref.read(audioServiceProvider).playSfx(
            outcome == AnswerOutcome.correct ? SfxId.correct : SfxId.wrong,
          ),
    );
    _record(outcome, selected: selected, timeMs: _clock.elapsedMs);
  }

  /// Pemeriksaan batas waktu (dipanggil ticker, bisa dipanggil langsung di test).
  @visibleForTesting
  void tick() {
    if (!state.canUseLifeline) return;
    final remainingMs = GameConfig.questionSeconds * 1000 - _clock.elapsedMs;
    if (remainingMs <= 0) {
      _timeout();
      return;
    }
    _setRemaining((remainingMs / 1000).ceil());
  }

  void _timeout() {
    _stopClock();
    _setRemaining(0);
    unawaited(ref.read(audioServiceProvider).playSfx(SfxId.wrong));
    // Pilihan yang sedang di-highlight TIDAK dihitung (harus dikunci).
    _record(
      AnswerOutcome.timeout,
      selected: null,
      timeMs: GameConfig.questionSeconds * 1000,
    );
  }

  void _record(
    AnswerOutcome outcome, {
    required int? selected,
    required int timeMs,
  }) {
    final record = AnswerRecord(
      level: state.level,
      questionId: state.currentQuestion.source.id,
      selectedIndex: selected,
      outcome: outcome,
      timeMs: timeMs,
      lifelineUsed: state.levelLifeline,
      pointsEarned: pointsFor(state.level, outcome),
    );
    state = state.copyWith(
      phase: GamePhase.revealing,
      answers: [...state.answers, record],
    );
  }

  /// Lanjut ke level berikutnya, atau selesai setelah level 15.
  void next() {
    if (state.phase != GamePhase.revealing) return;
    if (state.levelIndex >= GameConfig.totalLevels - 1) {
      state = state.copyWith(phase: GamePhase.finished);
      final finishedAt = DateTime.now();
      final totalMs = state.answers.fold(0, (s, r) => s + r.timeMs);
      final startedAt = finishedAt.subtract(Duration(milliseconds: totalMs));
      final profile = ref.read(activeProfileProvider);
      final profileId = profile?.id ?? 1;

      final duelState = ref.read(duelControllerProvider);
      final mode = duelState != null ? GameMode.duel : GameMode.solo;

      final sessionResult = GameSessionResult(
        id: '${startedAt.millisecondsSinceEpoch}_$profileId',
        profileId: profileId,
        seed: arg.seed,
        mode: mode,
        startedAt: startedAt,
        finishedAt: finishedAt,
        questions: state.questions,
        answers: state.answers,
        duelId: duelState != null ? 'duel_${duelState.seed}' : null,
      );
      ref.read(lastSessionProvider.notifier).state = sessionResult;
      ref.read(newlyUnlockedAchievementsProvider.notifier).state = const [];
      unawaited(_persistAndEvaluate(sessionResult));
      return;
    }
    state = state.copyWith(
      levelIndex: state.levelIndex + 1,
      clearSelected: true,
      removed: const {},
      clearLifeline: true,
      clearPhoneMessage: true,
      clearResume: true,
    );
    _present();
  }

  // -------------------------------------------------------------- bantuan

  void useFiftyFifty() {
    if (!state.canUseLifeline || state.fiftyUsed) return;
    final removed = lifelines.fiftyFifty(
      state.currentQuestion.correctIndex,
      _lifelineRng,
    );
    final selectionRemoved = removed.contains(state.selectedIndex);
    unawaited(ref.read(audioServiceProvider).playSfx(SfxId.lifeline));
    state = state.copyWith(
      fiftyUsed: true,
      removed: removed,
      levelLifeline: Lifeline.fiftyFifty,
      phase: selectionRemoved ? GamePhase.answering : state.phase,
      clearSelected: selectionRemoved,
    );
  }

  void usePhone(PhoneContact contact) {
    if (!state.canUseLifeline || state.phoneUsed) return;
    final q = state.currentQuestion;
    final String message;
    if (contact == PhoneContact.dosen) {
      message = Strings.dosenSays(lifelines.dosenHint(q.source));
    } else {
      final guess = lifelines.seniorGuess(
        q.correctIndex,
        q.difficulty,
        _lifelineRng,
        state.removed,
      );
      final template = Strings.seniorTemplates[
          _lifelineRng.nextInt(Strings.seniorTemplates.length)];
      message = template.replaceAll('{L}', 'ABCD'[guess]);
    }
    _stopClock();
    unawaited(ref.read(audioServiceProvider).setDucked(true));
    unawaited(ref.read(audioServiceProvider).playSfx(SfxId.ring));
    state = state.copyWith(
      phase: GamePhase.phoneCall,
      resumePhase: state.phase,
      phoneUsed: true,
      phoneMessage: message,
      levelLifeline: contact == PhoneContact.dosen
          ? Lifeline.phoneDosen
          : Lifeline.phoneSenior,
    );
  }

  void closePhone() {
    if (state.phase != GamePhase.phoneCall) return;
    state = state.copyWith(
      phase: state.resumePhase ?? GamePhase.answering,
      clearResume: true,
      clearPhoneMessage: true,
    );
    _startClock();
    unawaited(ref.read(audioServiceProvider).setDucked(false));
  }

  // ------------------------------------------------------ lifecycle / jeda

  /// Aplikasi ke background: jeda timer & sembunyikan soal.
  void pause() {
    if (!state.canUseLifeline) return;
    _stopClock();
    unawaited(ref.read(audioServiceProvider).pauseAll());
    state = state.copyWith(phase: GamePhase.paused, resumePhase: state.phase);
  }

  /// Hanya lewat tombol "Lanjut Main".
  void resume() {
    if (state.phase != GamePhase.paused) return;
    state = state.copyWith(
      phase: state.resumePhase ?? GamePhase.answering,
      clearResume: true,
    );
    _startClock();
    unawaited(ref.read(audioServiceProvider).resumeBgm());
  }

  // ------------------------------------------------------------- internal

  Future<void> _persistAndEvaluate(GameSessionResult latest) async {
    try {
      final sessionRepo = ref.read(sessionRepositoryProvider);
      await sessionRepo.saveSessionResult(latest);

      final achievementRepo = ref.read(achievementRepositoryProvider);
      final unlockedBefore =
          await achievementRepo.getUnlockedAchievements(latest.profileId);
      final history = await sessionRepo.getProfileHistory(latest.profileId);
      final allAnswers =
          await sessionRepo.getAllAnswersForProfile(latest.profileId);

      // Hitung akumulasi jawaban benar per kategori dari riwayat DB
      final bank = ref.read(questionBankProvider).valueOrNull ?? const [];
      final categoryById = {for (final q in bank) q.id: q.category};

      final extraCorrectByCategory = <Category, int>{};
      for (final ans in allAnswers) {
        if (ans.outcome == AnswerOutcome.correct.name) {
          final cat = categoryById[ans.questionId];
          if (cat != null) {
            extraCorrectByCategory[cat] =
                (extraCorrectByCategory[cat] ?? 0) + 1;
          }
        }
      }

      // Evaluasi aturan standar (sesi sebelumnya tidak perlu duplikat latest)
      final newly = evaluateAchievements(
        latest: latest,
        allSessions: const [],
        unlockedBefore: unlockedBefore,
      );

      // Tambahkan pengecekan akumulasi lintas sesi dari DB
      void checkAccum(AchievementId id, bool cond) {
        if (cond && !unlockedBefore.contains(id) && !newly.contains(id)) {
          newly.add(id);
        }
      }

      checkAccum(AchievementId.loyal, history.length >= 20);
      checkAccum(AchievementId.islamic,
          (extraCorrectByCategory[Category.keislaman] ?? 0) >= 10);
      checkAccum(AchievementId.sundanese,
          (extraCorrectByCategory[Category.sunda] ?? 0) >= 10);
      checkAccum(AchievementId.historian,
          (extraCorrectByCategory[Category.sejarah] ?? 0) >= 10);

      if (newly.isNotEmpty) {
        await achievementRepo.unlockAchievements(latest.profileId, newly);
        ref.read(newlyUnlockedAchievementsProvider.notifier).state = newly;
      }
    } catch (_) {
      // Jangan ganggu alur UI apabila persistensi gagal di mode memory/test.
    }
  }

  void _setRemaining(int seconds) {
    final notifier = ref.read(remainingSecondsProvider(arg).notifier);
    if (notifier.state != seconds) {
      notifier.state = seconds;
      if (seconds > 0 && seconds <= GameConfig.dangerSeconds) {
        unawaited(ref.read(audioServiceProvider).playSfx(SfxId.tick));
      }
    }
  }

  void _startClock() {
    _clock.start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
  }

  void _stopClock() {
    _ticker?.cancel();
    _ticker = null;
    _clock.stop();
  }

  void _cancelTimers() {
    _ticker?.cancel();
    _phaseTimer?.cancel();
  }
}
