import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kuin/core/constants/game_config.dart';
import 'package:kuin/data/models/question.dart';
import 'package:kuin/domain/question_picker.dart';

List<Question> _bank({int perTier = 10}) {
  const cats = Category.values;
  var n = 0;
  return [
    for (final d in Difficulty.values)
      for (var i = 0; i < perTier; i++)
        Question(
          id: '${d.name}-${n++}',
          category: cats[i % cats.length],
          difficulty: d,
          text: 'Soal $n',
          options: ['a', 'b', 'c', 'd'],
          answerIndex: i % 4,
          hint: 'h',
          explanation: 'e',
          source: 's',
          verified: true,
          shuffle: i != 0,
        ),
  ];
}

void main() {
  test('memilih 15 soal dengan distribusi 5/5/5', () {
    final picked = pickQuestions(bank: _bank(), seed: 1);
    expect(picked, hasLength(15));
    for (var i = 0; i < 15; i++) {
      expect(picked[i].level, i + 1);
      expect(
        picked[i].difficulty,
        Difficulty.values[i ~/ GameConfig.questionsPerTier],
      );
    }
    expect(picked.map((s) => s.source.id).toSet(), hasLength(15));
  });

  test('seed sama menghasilkan hasil identik', () {
    final a = pickQuestions(bank: _bank(), seed: 42);
    final b = pickQuestions(bank: _bank(), seed: 42);
    expect(
      a.map((s) => '${s.source.id}:${s.optionOrder}').toList(),
      b.map((s) => '${s.source.id}:${s.optionOrder}').toList(),
    );
    final c = pickQuestions(bank: _bank(), seed: 43);
    expect(
      a.map((s) => s.source.id).toList(),
      isNot(c.map((s) => s.source.id).toList()),
    );
  });

  test('mengutamakan soal yang belum pernah dilihat', () {
    final bank = _bank();
    final seen = {
      for (final q
          in bank.where((q) => q.difficulty == Difficulty.easy).take(5))
        q.id,
    };
    for (var seed = 0; seed < 20; seed++) {
      final picked =
          pickQuestions(bank: bank, seed: seed, recentlySeenIds: seen);
      final easyIds = picked.take(5).map((s) => s.source.id);
      expect(easyIds.any(seen.contains), isFalse);
    }
  });

  test('maksimal 2 kategori sama berurutan', () {
    for (var seed = 0; seed < 50; seed++) {
      final picked = pickQuestions(bank: _bank(), seed: seed);
      for (var i = 2; i < picked.length; i++) {
        final same =
            picked[i].source.category == picked[i - 1].source.category &&
                picked[i - 1].source.category == picked[i - 2].source.category;
        expect(same, isFalse, reason: 'seed $seed level ${i + 1}');
      }
    }
  });

  test('opsi diacak, kecuali shuffle=false; jawaban benar tetap terlacak', () {
    final picked = pickQuestions(bank: _bank(), seed: 7);
    for (final s in picked) {
      expect(s.optionOrder.toSet(), {0, 1, 2, 3});
      if (!s.source.shuffle) expect(s.optionOrder, [0, 1, 2, 3]);
      expect(s.optionOrder[s.correctIndex], s.source.answerIndex);
    }
  });

  test('melempar exception saat bank kurang', () {
    expect(
      () => pickQuestions(bank: _bank(perTier: 4), seed: 1),
      throwsA(isA<InsufficientQuestionsException>()),
    );
  });

  test('soal belum verified dibuang jika onlyVerified', () {
    final bank = _bank()
        .map((q) => Question(
              id: q.id,
              category: q.category,
              difficulty: q.difficulty,
              text: q.text,
              options: q.options,
              answerIndex: q.answerIndex,
              hint: q.hint,
              explanation: q.explanation,
              source: q.source,
              verified: false,
              shuffle: q.shuffle,
            ))
        .toList();
    expect(
      () => pickQuestions(bank: bank, seed: 1),
      throwsA(isA<InsufficientQuestionsException>()),
    );
    expect(
        pickQuestions(bank: bank, seed: 1, onlyVerified: false), hasLength(15));
  });

  test('soal kedaluwarsa tidak dipilih', () {
    final bank = _bank();
    const expired = Question(
      id: 'old',
      category: Category.sejarah,
      difficulty: Difficulty.easy,
      text: 't',
      options: ['a', 'b', 'c', 'd'],
      answerIndex: 0,
      hint: 'h',
      explanation: 'e',
      source: 's',
      verified: true,
      shuffle: true,
      validUntil: '2020',
    );
    for (var seed = 0; seed < 30; seed++) {
      final picked = pickQuestions(
        bank: [expired, ...bank],
        seed: seed,
        currentYear: 2026,
      );
      expect(picked.any((s) => s.source.id == 'old'), isFalse);
    }
    expect(Random(1).nextInt(2), isNotNull); // pastikan import dipakai
  });
}
