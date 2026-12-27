import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuin/core/audio/audio_service.dart';
import 'package:kuin/core/utils/game_clock.dart';
import 'package:kuin/core/db/app_database.dart';
import 'package:kuin/data/models/game_session.dart';
import 'package:kuin/data/models/profile.dart';
import 'package:kuin/data/models/question.dart';
import 'package:kuin/data/repositories/question_repository.dart';
import 'package:kuin/data/repositories/session_repository.dart';
import 'package:kuin/data/repositories/repositories_provider.dart';
import 'package:kuin/features/game/game_controller.dart';
import 'package:kuin/features/game/game_state.dart';
import 'package:kuin/features/profile/profile_provider.dart';

import '../helpers/test_bank.dart';

class FakeSessionRepository extends SessionRepository {
  FakeSessionRepository() : super(AppDatabase());

  @override
  Future<void> saveSessionResult(GameSessionResult result) async {}
}

class FakeClock implements GameClock {
  int ms = 0;
  bool running = false;

  @override
  int get elapsedMs => ms;

  @override
  void start() => running = true;

  @override
  void stop() => running = false;

  @override
  void reset() => ms = 0;
}

class RecordingAudioService extends NoopAudioService {
  final List<SfxId> sfx = [];
  bool ducked = false;
  bool paused = false;

  @override
  Future<void> playSfx(SfxId sfx) async => this.sfx.add(sfx);

  @override
  Future<void> setDucked(bool ducked) async => this.ducked = ducked;

  @override
  Future<void> pauseAll() async => paused = true;

  @override
  Future<void> resumeBgm() async => paused = false;
}

void main() {
  const args = GameArgs(11);
  late FakeClock clock;
  late RecordingAudioService audio;
  late ProviderContainer container;

  GameController ctrl() =>
      container.read(gameControllerProvider(args).notifier);
  GameState state() => container.read(gameControllerProvider(args));

  setUp(() async {
    clock = FakeClock();
    audio = RecordingAudioService();
    container = ProviderContainer(overrides: [
      questionBankProvider.overrideWith((ref) async => testBank()),
      gameClockFactoryProvider.overrideWithValue(() => clock),
      audioServiceProvider.overrideWithValue(audio),
      sessionRepositoryProvider.overrideWithValue(FakeSessionRepository()),
      activeProfileProvider.overrideWith((ref) => ActiveProfileNotifier(
            null,
            initialProfile: Profile(
              id: 1,
              name: 'Test Profile',
              avatarIndex: 0,
              createdAt: DateTime.now(),
            ),
          )),
    ]);
    await container.read(questionBankProvider.future);
    // Menjaga provider autoDispose tetap hidup selama test.
    container.listen(gameControllerProvider(args), (_, __) {});
    container.listen(remainingSecondsProvider(args), (_, __) {});
  });

  tearDown(() => container.dispose());

  void startLevel() {
    if (state().phase == GamePhase.intro) ctrl().begin();
    ctrl().startAnswering();
  }

  void answer({required bool correct}) {
    startLevel();
    final q = state().currentQuestion;
    final pick = correct ? q.correctIndex : (q.correctIndex + 1) % 4;
    ctrl().selectOption(pick);
    ctrl().lockAnswer();
    ctrl().revealAnswer();
  }

  test(
      'alur state machine: intro → presenting → answering → selected → '
      'locked → revealing → level berikutnya', () {
    expect(state().phase, GamePhase.intro);
    expect(state().questions, hasLength(15));
    ctrl().begin();
    expect(state().phase, GamePhase.presenting);
    ctrl().startAnswering();
    expect(state().phase, GamePhase.answering);
    expect(clock.running, isTrue);

    final correct = state().currentQuestion.correctIndex;
    ctrl().selectOption(correct);
    expect(state().phase, GamePhase.selected);
    ctrl().selectOption((correct + 1) % 4); // ganti pilihan
    expect(state().selectedIndex, (correct + 1) % 4);
    ctrl().selectOption(correct);

    ctrl().lockAnswer();
    expect(state().phase, GamePhase.locked);
    expect(clock.running, isFalse);
    ctrl().selectOption((correct + 1) % 4); // terkunci: diabaikan
    expect(state().selectedIndex, correct);

    ctrl().revealAnswer();
    expect(state().phase, GamePhase.revealing);
    expect(state().answers.single.outcome, AnswerOutcome.correct);
    expect(state().scorePercent, 4);

    ctrl().next();
    expect(state().level, 2);
    expect(state().selectedIndex, isNull);
    expect(state().phase, GamePhase.presenting);
  });

  test('tombol Jawaban Final wajib: tanpa memilih tidak bisa dikunci', () {
    startLevel();
    ctrl().lockAnswer();
    expect(state().phase, GamePhase.answering);
  });

  test('jawaban salah: 0 poin dan game lanjut', () {
    answer(correct: false);
    expect(state().answers.single.outcome, AnswerOutcome.wrong);
    expect(state().scorePercent, 0);
    ctrl().next();
    expect(state().level, 2);
  });

  test('waktu habis: dianggap salah, pilihan yang tersorot tidak dihitung', () {
    startLevel();
    final q = state().currentQuestion;
    ctrl().selectOption(q.correctIndex); // tersorot tapi tidak dikunci
    clock.ms = 29000;
    ctrl().tick();
    expect(container.read(remainingSecondsProvider(args)), 1);
    expect(state().phase, GamePhase.selected);

    clock.ms = 30000;
    ctrl().tick();
    expect(state().phase, GamePhase.revealing);
    final record = state().answers.single;
    expect(record.outcome, AnswerOutcome.timeout);
    expect(record.selectedIndex, isNull);
    expect(record.pointsEarned, 0);
  });

  test('50:50 hanya 1×, menghapus 2 opsi salah', () {
    startLevel();
    final correct = state().currentQuestion.correctIndex;
    ctrl().useFiftyFifty();
    expect(state().fiftyUsed, isTrue);
    expect(state().removed, hasLength(2));
    expect(state().removed.contains(correct), isFalse);

    final before = state().removed;
    ctrl().useFiftyFifty();
    expect(state().removed, before);

    ctrl().selectOption(before.first); // opsi terhapus tidak bisa dipilih
    expect(state().selectedIndex, isNull);
  });

  test('50:50 menghapus pilihan yang sedang tersorot → kembali ke answering',
      () {
    startLevel();
    final correct = state().currentQuestion.correctIndex;
    final wrong = (correct + 1) % 4;
    ctrl().selectOption(wrong);
    ctrl().useFiftyFifty();
    if (state().removed.contains(wrong)) {
      expect(state().phase, GamePhase.answering);
      expect(state().selectedIndex, isNull);
    } else {
      expect(state().phase, GamePhase.selected);
    }
  });

  test('Telepon 1× per sesi, timer dijeda saat dialog terbuka', () {
    startLevel();
    clock.ms = 5000;
    ctrl().usePhone(PhoneContact.dosen);
    expect(state().phase, GamePhase.phoneCall);
    expect(clock.running, isFalse);
    expect(state().phoneMessage, contains('Petunjuk'));
    expect(state().phoneUsed, isTrue);

    ctrl().closePhone();
    expect(state().phase, GamePhase.answering);
    expect(clock.running, isTrue);
    expect(clock.ms, 5000);

    ctrl().usePhone(PhoneContact.senior); // sudah dipakai
    expect(state().phase, GamePhase.answering);
  });

  test('Telepon Senior menyebut satu huruf jawaban', () {
    startLevel();
    ctrl().usePhone(PhoneContact.senior);
    expect(state().phoneMessage, matches(RegExp(r'[ABCD]')));
    expect(state().levelLifeline, Lifeline.phoneSenior);
  });

  test('pause saat background menghentikan timer; lanjut lewat resume', () {
    startLevel();
    clock.ms = 7000;
    ctrl().selectOption(0);
    ctrl().pause();
    expect(state().phase, GamePhase.paused);
    expect(clock.running, isFalse);

    ctrl().tick(); // tidak ada efek saat paused
    expect(state().phase, GamePhase.paused);

    ctrl().resume();
    expect(state().phase, GamePhase.selected);
    expect(clock.running, isTrue);
    expect(state().selectedIndex, 0);
  });

  test('bantuan tercatat pada level yang memakainya', () {
    startLevel();
    ctrl().useFiftyFifty();
    final correct = state().currentQuestion.correctIndex;
    ctrl().selectOption(correct);
    ctrl().lockAnswer();
    ctrl().revealAnswer();
    expect(state().answers.single.lifelineUsed, Lifeline.fiftyFifty);
    ctrl().next();
    expect(state().levelLifeline, isNull);
    expect(state().fiftyUsed, isTrue); // tetap terpakai untuk sesi ini
    expect(state().removed, isEmpty);
  });

  test('15 jawaban benar = 100% dan hasil sesi tersimpan', () {
    for (var i = 0; i < 15; i++) {
      answer(correct: true);
      ctrl().next();
    }
    expect(state().phase, GamePhase.finished);
    final session = container.read(lastSessionProvider)!;
    expect(session.scorePercent, 100);
    expect(session.answers, hasLength(15));
  });

  test('campuran benar/salah/timeout tetap sampai level 15', () {
    for (var i = 0; i < 15; i++) {
      if (i % 3 == 0) {
        answer(correct: true);
      } else if (i % 3 == 1) {
        answer(correct: false);
      } else {
        startLevel();
        clock.ms = 30000;
        ctrl().tick();
      }
      ctrl().next();
    }
    expect(state().phase, GamePhase.finished);
    final session = container.read(lastSessionProvider)!;
    expect(session.answers, hasLength(15));
    expect(session.scorePercent, lessThan(100));
  });

  test('bank kurang → state error, bukan crash', () async {
    final small = ProviderContainer(overrides: [
      questionBankProvider.overrideWith((ref) async => testBank(perTier: 3)),
      gameClockFactoryProvider.overrideWithValue(FakeClock.new),
    ]);
    addTearDown(small.dispose);
    await small.read(questionBankProvider.future);
    expect(small.read(gameControllerProvider(args)).phase, GamePhase.error);
  });

  test('hook audio & ducking aktif di momen kunci', () {
    startLevel();
    final correct = state().currentQuestion.correctIndex;
    ctrl().useFiftyFifty();
    expect(audio.sfx, contains(SfxId.lifeline));

    ctrl().selectOption(correct);
    ctrl().lockAnswer();
    expect(audio.ducked, isTrue);
    expect(audio.sfx, contains(SfxId.lock));

    ctrl().revealAnswer();
    expect(audio.ducked, isFalse);
    expect(audio.sfx, contains(SfxId.correct));

    ctrl().next();
    ctrl().startAnswering();
    clock.ms = 26000; // sisa 4 detik
    ctrl().tick();
    expect(audio.sfx, contains(SfxId.tick));

    ctrl().pause();
    expect(audio.paused, isTrue);
    ctrl().resume();
    expect(audio.paused, isFalse);
  });
}
