import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kuin/core/constants/game_config.dart';
import 'package:kuin/data/models/game_session.dart';
import 'package:kuin/data/models/question.dart';
import 'package:kuin/domain/lifelines.dart';
import 'package:kuin/domain/scoring.dart';

AnswerRecord _rec(int level, AnswerOutcome o, {int timeMs = 1000}) =>
    AnswerRecord(
      level: level,
      questionId: 'q$level',
      selectedIndex: 0,
      outcome: o,
      timeMs: timeMs,
      lifelineUsed: null,
      pointsEarned: pointsFor(level, o),
    );

GameSessionResult _session(List<AnswerRecord> a) => GameSessionResult(
      id: 'test_session_1',
      profileId: 1,
      seed: 1,
      mode: GameMode.solo,
      startedAt: DateTime(2026, 1, 1),
      finishedAt: DateTime(2026, 1, 1, 0, 5),
      questions: const [],
      answers: a,
    );

void main() {
  group('scoring', () {
    test('bobot level berjumlah 100', () {
      expect(GameConfig.levelPoints.length, GameConfig.totalLevels);
      expect(GameConfig.levelPoints.reduce((a, b) => a + b), 100);
    });

    test('semua benar = 100, salah/timeout = 0', () {
      final all = [
        for (var l = 1; l <= 15; l++) _rec(l, AnswerOutcome.correct),
      ];
      expect(totalPercent(all), 100);
      expect(pointsFor(3, AnswerOutcome.wrong), 0);
      expect(pointsFor(15, AnswerOutcome.timeout), 0);
      expect(pointsFor(1, AnswerOutcome.correct), 4);
      expect(pointsFor(6, AnswerOutcome.correct), 6);
      expect(pointsFor(11, AnswerOutcome.correct), 10);
    });

    test('batas julukan', () {
      expect(titleFor(0).title, 'Nyasar ke Cibiru');
      expect(titleFor(19).title, 'Nyasar ke Cibiru');
      expect(titleFor(20).title, 'Mahasiswa Numpang Lewat');
      expect(titleFor(39).title, 'Mahasiswa Numpang Lewat');
      expect(titleFor(40).title, 'Maba Baru Kelar PBAK');
      expect(titleFor(59).title, 'Maba Baru Kelar PBAK');
      expect(titleFor(60).title, 'Mahasiswa Aktif (Kadang-kadang)');
      expect(titleFor(79).title, 'Mahasiswa Aktif (Kadang-kadang)');
      expect(titleFor(80).title, 'Aktivis Kampus');
      expect(titleFor(99).title, 'Aktivis Kampus');
      expect(titleFor(100).title, startsWith('UIN Sejati'));
    });

    test('urutan peringkat: persen desc lalu waktu asc', () {
      final high = _session([
        _rec(14, AnswerOutcome.correct, timeMs: 9000),
        _rec(15, AnswerOutcome.correct, timeMs: 9000),
      ]);
      final fast = _session([_rec(11, AnswerOutcome.correct, timeMs: 1000)]);
      final slow = _session([_rec(11, AnswerOutcome.correct, timeMs: 5000)]);
      final list = [slow, high, fast]..sort(compareRank);
      expect(list, [high, fast, slow]);
      expect(compareRank(fast, fast), 0);
    });
  });

  group('lifelines', () {
    test('50:50 selalu menghapus 2 jawaban salah, tidak pernah yang benar', () {
      final rng = Random(3);
      for (var i = 0; i < 500; i++) {
        final correct = i % 4;
        final removed = fiftyFifty(correct, rng);
        expect(removed, hasLength(2));
        expect(removed.contains(correct), isFalse);
      }
    });

    test('akurasi Senior mendekati konfigurasi', () {
      for (final d in Difficulty.values) {
        final rng = Random(99);
        const n = 4000;
        var hit = 0;
        for (var i = 0; i < n; i++) {
          if (seniorGuess(1, d, rng, const {}) == 1) hit++;
        }
        expect(hit / n, closeTo(GameConfig.seniorAccuracy[d]!, 0.03));
      }
    });

    test('tebakan salah Senior tidak memilih opsi yang sudah dihapus', () {
      final rng = Random(5);
      for (var i = 0; i < 500; i++) {
        final g = seniorGuess(0, Difficulty.hard, rng, const {1, 2});
        expect(g == 0 || g == 3, isTrue);
      }
    });
  });
}
