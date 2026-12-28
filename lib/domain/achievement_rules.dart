import '../data/models/achievement.dart';
import '../data/models/game_session.dart';
import '../data/models/question.dart';

List<AchievementId> evaluateAchievements({
  required GameSessionResult latest,
  required List<GameSessionResult> allSessions,
  required Set<AchievementId> unlockedBefore,
  bool isDuelWinner = false,
}) {
  final newUnlocked = <AchievementId>[];

  bool isUnlocked(AchievementId id) =>
      unlockedBefore.contains(id) || newUnlocked.contains(id);

  // 1. firstGame: Menyelesaikan sesi pertama
  if (!isUnlocked(AchievementId.firstGame)) {
    newUnlocked.add(AchievementId.firstGame);
  }

  // 2. uinSejati: Skor 100%
  if (!isUnlocked(AchievementId.uinSejati) && latest.scorePercent == 100) {
    newUnlocked.add(AchievementId.uinSejati);
  }

  // 3. noLifeline: Skor >= 80% tanpa bantuan
  if (!isUnlocked(AchievementId.noLifeline) &&
      latest.scorePercent >= 80 &&
      latest.lifelinesUsed == 0) {
    newUnlocked.add(AchievementId.noLifeline);
  }

  // 4. speedster: Menjawab benar < 5 detik sebanyak 5x dalam 1 sesi
  if (!isUnlocked(AchievementId.speedster)) {
    final fastCorrectCount = latest.answers
        .where((a) => a.outcome == AnswerOutcome.correct && a.timeMs < 5000)
        .length;
    if (fastCorrectCount >= 5) {
      newUnlocked.add(AchievementId.speedster);
    }
  }

  // 5. perfectHard: Semua soal level 11-15 benar
  if (!isUnlocked(AchievementId.perfectHard)) {
    final hardCorrectCount = latest.answers
        .where((a) => a.level >= 11 && a.outcome == AnswerOutcome.correct)
        .length;
    if (hardCorrectCount == 5) {
      newUnlocked.add(AchievementId.perfectHard);
    }
  }

  // Aggregate category counts across all sessions
  final totalSessions = [...allSessions, latest];

  int countCategoryCorrect(Category category) {
    int total = 0;
    for (var session in totalSessions) {
      for (var answer in session.answers) {
        if (answer.outcome == AnswerOutcome.correct) {
          final questionIndex = session.questions
              .indexWhere((q) => q.source.id == answer.questionId);
          if (questionIndex != -1) {
            if (session.questions[questionIndex].source.category == category) {
              total++;
            }
          }
        }
      }
    }
    return total;
  }

  // 6. islamic: 10 soal keislaman benar
  if (!isUnlocked(AchievementId.islamic) &&
      countCategoryCorrect(Category.keislaman) >= 10) {
    newUnlocked.add(AchievementId.islamic);
  }

  // 7. sundanese: 10 soal sunda benar
  if (!isUnlocked(AchievementId.sundanese) &&
      countCategoryCorrect(Category.sunda) >= 10) {
    newUnlocked.add(AchievementId.sundanese);
  }

  // 8. historian: 10 soal sejarah benar
  if (!isUnlocked(AchievementId.historian) &&
      countCategoryCorrect(Category.sejarah) >= 10) {
    newUnlocked.add(AchievementId.historian);
  }

  // 9. loyal: Menyelesaikan 20 sesi
  if (!isUnlocked(AchievementId.loyal) && totalSessions.length >= 20) {
    newUnlocked.add(AchievementId.loyal);
  }

  // 10. duelWin: Menang di mode Tantang Teman
  if (!isUnlocked(AchievementId.duelWin) &&
      latest.mode == GameMode.duel &&
      isDuelWinner) {
    newUnlocked.add(AchievementId.duelWin);
  }

  return newUnlocked;
}
