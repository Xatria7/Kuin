import 'package:flutter_test/flutter_test.dart';
import 'package:kuin/data/models/achievement.dart';
import 'package:kuin/data/models/game_session.dart';
import 'package:kuin/data/models/question.dart';
import 'package:kuin/domain/achievement_rules.dart';
import 'package:kuin/domain/scoring.dart';

void main() {
  AnswerRecord makeAnswer(int level, AnswerOutcome outcome,
      {int timeMs = 10000, Lifeline? lifeline, String qId = 'sej-001'}) {
    return AnswerRecord(
      level: level,
      questionId: qId,
      selectedIndex: outcome == AnswerOutcome.correct ? 0 : 1,
      outcome: outcome,
      timeMs: timeMs,
      lifelineUsed: lifeline,
      pointsEarned: pointsFor(level, outcome),
    );
  }

  GameSessionResult makeSession({
    int percent = 100,
    List<AnswerRecord>? answers,
    GameMode mode = GameMode.solo,
  }) {
    final defaultAnswers = List.generate(
      15,
      (i) => makeAnswer(i + 1, AnswerOutcome.correct),
    );

    return GameSessionResult(
      id: 'session_1',
      profileId: 1,
      seed: 42,
      mode: mode,
      startedAt: DateTime.now(),
      finishedAt: DateTime.now(),
      questions: const [],
      answers: answers ?? defaultAnswers,
    );
  }

  group('achievement_rules', () {
    test('unlocks firstGame on first session', () {
      final session = makeSession();
      final unlocked = evaluateAchievements(
        latest: session,
        allSessions: [],
        unlockedBefore: {},
      );

      expect(unlocked, contains(AchievementId.firstGame));
    });

    test('unlocks uinSejati on 100% score', () {
      final session = makeSession(percent: 100);
      final unlocked = evaluateAchievements(
        latest: session,
        allSessions: [],
        unlockedBefore: {},
      );

      expect(unlocked, contains(AchievementId.uinSejati));
    });

    test('unlocks noLifeline on >= 80% score without lifelines', () {
      final session = makeSession();
      final unlocked = evaluateAchievements(
        latest: session,
        allSessions: [],
        unlockedBefore: {},
      );

      expect(unlocked, contains(AchievementId.noLifeline));
    });

    test('unlocks speedster when 5 correct answers are < 5s', () {
      final fastAnswers = List.generate(
        15,
        (i) => makeAnswer(i + 1, AnswerOutcome.correct,
            timeMs: i < 5 ? 3000 : 12000),
      );
      final session = makeSession(answers: fastAnswers);
      final unlocked = evaluateAchievements(
        latest: session,
        allSessions: [],
        unlockedBefore: {},
      );

      expect(unlocked, contains(AchievementId.speedster));
    });

    test('unlocks perfectHard when all level 11-15 are correct', () {
      final session = makeSession();
      final unlocked = evaluateAchievements(
        latest: session,
        allSessions: [],
        unlockedBefore: {},
      );

      expect(unlocked, contains(AchievementId.perfectHard));
    });

    test('unlocks duelWin only when isDuelWinner is true', () {
      final duelSession = makeSession(mode: GameMode.duel);

      final notWinner = evaluateAchievements(
        latest: duelSession,
        allSessions: [],
        unlockedBefore: {},
        isDuelWinner: false,
      );
      expect(notWinner, isNot(contains(AchievementId.duelWin)));

      final winner = evaluateAchievements(
        latest: duelSession,
        allSessions: [],
        unlockedBefore: {},
        isDuelWinner: true,
      );
      expect(winner, contains(AchievementId.duelWin));
    });

    test('does not unlock achievements twice', () {
      final session = makeSession();
      final unlocked = evaluateAchievements(
        latest: session,
        allSessions: [],
        unlockedBefore: {
          AchievementId.firstGame,
          AchievementId.uinSejati,
        },
      );
      expect(unlocked, isNot(contains(AchievementId.firstGame)));
      expect(unlocked, isNot(contains(AchievementId.uinSejati)));
    });
  });
}
