import 'dart:math';

import '../core/constants/game_config.dart';
import '../data/models/question.dart';

/// 50:50 — mengembalikan 2 indeks salah yang disembunyikan.
Set<int> fiftyFifty(int correctIndex, Random rng) {
  final wrong = [
    for (var i = 0; i < 4; i++)
      if (i != correctIndex) i,
  ]..shuffle(rng);
  return wrong.take(2).toSet();
}

/// Tebakan Senior. Benar dengan peluang [GameConfig.seniorAccuracy];
/// tebakan salah dipilih dari opsi yang belum dihapus.
int seniorGuess(
  int correctIndex,
  Difficulty difficulty,
  Random rng,
  Set<int> removed,
) {
  final accuracy = GameConfig.seniorAccuracy[difficulty]!;
  if (rng.nextDouble() < accuracy) return correctIndex;
  final options = [
    for (var i = 0; i < 4; i++)
      if (i != correctIndex && !removed.contains(i)) i,
  ];
  if (options.isEmpty) return correctIndex;
  return options[rng.nextInt(options.length)];
}

/// Petunjuk Dosen (tidak menyebut jawaban).
String dosenHint(Question question) => question.hint;
