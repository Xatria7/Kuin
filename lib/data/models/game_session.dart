import 'question.dart';

/// Catatan jawaban untuk satu level.
class AnswerRecord {
  const AnswerRecord({
    required this.level,
    required this.questionId,
    required this.selectedIndex,
    required this.outcome,
    required this.timeMs,
    required this.lifelineUsed,
    required this.pointsEarned,
  });

  final int level;
  final String questionId;

  /// Indeks pada urutan yang tampil; null jika waktu habis.
  final int? selectedIndex;
  final AnswerOutcome outcome;
  final int timeMs;
  final Lifeline? lifelineUsed;
  final int pointsEarned;
}

/// Hasil satu sesi yang sudah selesai (15 level).
class GameSessionResult {
  const GameSessionResult({
    required this.id,
    required this.profileId,
    required this.seed,
    required this.mode,
    required this.startedAt,
    required this.finishedAt,
    required this.questions,
    required this.answers,
    this.duelId,
  });

  final String id;
  final int profileId;
  final int seed;
  final GameMode mode;
  final DateTime startedAt;
  final DateTime finishedAt;
  final List<SessionQuestion> questions;
  final List<AnswerRecord> answers;
  final String? duelId;

  int get scorePercent => answers.fold(0, (s, r) => s + r.pointsEarned);

  int get totalTimeMs => answers.fold(0, (s, r) => s + r.timeMs);

  int countOf(AnswerOutcome o) => answers.where((a) => a.outcome == o).length;

  int get lifelinesUsed => answers.where((a) => a.lifelineUsed != null).length;
}
