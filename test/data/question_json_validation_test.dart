import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kuin/core/constants/game_config.dart';
import 'package:kuin/data/models/question.dart';
import 'package:kuin/data/question_validator.dart';
import 'package:kuin/domain/question_picker.dart';

void main() {
  final raw = File('assets/data/questions.json').readAsStringSync();

  test('bank soal lolos semua aturan validasi', () {
    expect(validateQuestionBank(raw), isEmpty);
  });

  test('validator menangkap pelanggaran', () {
    const bad = '''
{"questions":[{"id":"x-1","category":"lokasi","difficulty":"easy",
"question":"q","options":["A","A","B"],"answerIndex":7,"hint":"A","explanation":"",
"source":"","verified":"ya"}]}''';
    expect(validateQuestionBank(bad), isNotEmpty);
    expect(validateQuestionBank('bukan json'), isNotEmpty);
  });

  test('bank cukup untuk membuat sesi (min. 10 soal per tingkat)', () {
    final bank = parseQuestionBank(raw);
    for (final d in Difficulty.values) {
      expect(bank.where((q) => q.difficulty == d).length,
          greaterThanOrEqualTo(10));
    }
    expect(
      pickQuestions(
        bank: bank,
        seed: 1,
        onlyVerified: GameConfig.requireVerifiedQuestions,
      ),
      hasLength(15),
    );
  });
}
