import 'dart:math';

import '../core/constants/game_config.dart';
import '../data/models/question.dart';

class InsufficientQuestionsException implements Exception {
  const InsufficientQuestionsException(
      this.difficulty, this.needed, this.found);

  final Difficulty difficulty;
  final int needed;
  final int found;

  @override
  String toString() =>
      'InsufficientQuestionsException: butuh $needed soal ${difficulty.name}, '
      'hanya ada $found';
}

/// Memilih 15 soal (5 easy, 5 medium, 5 hard) secara deterministik dari [seed].
///
/// - Soal yang belum pernah dilihat diprioritaskan.
/// - Maksimal [GameConfig.maxSameCategoryInRow] kategori sama berurutan.
/// - Urutan opsi diacak kecuali `shuffle == false`.
/// - [currentYear] (opsional) dipakai untuk membuang soal yang sudah kedaluwarsa.
List<SessionQuestion> pickQuestions({
  required List<Question> bank,
  required int seed,
  Set<String> recentlySeenIds = const {},
  bool onlyVerified = true,
  int? currentYear,
}) {
  final rng = Random(seed);
  final result = <SessionQuestion>[];
  var level = 1;

  for (final tier in Difficulty.values) {
    final candidates = bank.where((q) {
      if (q.difficulty != tier) return false;
      if (onlyVerified && !q.verified) return false;
      final until = q.validUntilYear;
      if (currentYear != null && until != null && until < currentYear) {
        return false;
      }
      return true;
    }).toList();

    if (candidates.length < GameConfig.questionsPerTier) {
      throw InsufficientQuestionsException(
        tier,
        GameConfig.questionsPerTier,
        candidates.length,
      );
    }

    candidates.shuffle(rng);
    // Urutan stabil: belum dilihat dulu, sisanya tetap urutan acak.
    final unseen = candidates.where((q) => !recentlySeenIds.contains(q.id));
    final seen = candidates.where((q) => recentlySeenIds.contains(q.id));
    final remaining = [...unseen, ...seen];

    for (var i = 0; i < GameConfig.questionsPerTier; i++) {
      var pickIndex = remaining.indexWhere(
        (q) => !_violatesCategoryRule(result, q.category),
      );
      if (pickIndex == -1) pickIndex = 0;
      final question = remaining.removeAt(pickIndex);
      final order = [0, 1, 2, 3];
      if (question.shuffle) order.shuffle(rng);
      result.add(
        SessionQuestion(source: question, optionOrder: order, level: level),
      );
      level++;
    }
  }
  return result;
}

bool _violatesCategoryRule(List<SessionQuestion> chosen, Category category) {
  const max = GameConfig.maxSameCategoryInRow;
  if (chosen.length < max) return false;
  final tail = chosen.sublist(chosen.length - max);
  return tail.every((s) => s.source.category == category);
}
