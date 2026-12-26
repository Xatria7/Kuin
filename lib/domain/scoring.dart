import '../core/constants/game_config.dart';
import '../core/constants/result_titles.dart';
import '../data/models/game_session.dart';
import '../data/models/question.dart';

/// Poin untuk jawaban pada [level] (1..15).
int pointsFor(int level, AnswerOutcome outcome) =>
    outcome == AnswerOutcome.correct ? GameConfig.levelPoints[level - 1] : 0;

int totalPercent(List<AnswerRecord> answers) =>
    answers.fold(0, (sum, r) => sum + r.pointsEarned);

/// Julukan untuk persentase 0..100.
ResultTitle titleFor(int percent) {
  var selected = resultTitles.first;
  for (final t in resultTitles) {
    if (percent >= t.minPercent) selected = t;
  }
  return selected;
}

/// Urutan peringkat: persentase besar dulu, lalu total waktu lebih cepat.
/// Hasil negatif berarti [a] berperingkat lebih tinggi dari [b].
int compareRank(GameSessionResult a, GameSessionResult b) {
  final byScore = b.scorePercent.compareTo(a.scorePercent);
  if (byScore != 0) return byScore;
  return a.totalTimeMs.compareTo(b.totalTimeMs);
}
