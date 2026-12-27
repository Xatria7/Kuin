import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuin/data/models/game_session.dart';
import 'package:kuin/data/models/question.dart';
import 'package:kuin/features/duel/duel_controller.dart';
import 'package:kuin/features/duel/duel_state.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

  GameSessionResult makeSessionResult({
    required int profileId,
    required int scorePercent,
    required int totalTimeMs,
  }) {
    return GameSessionResult(
      id: 'session_test_$profileId',
      profileId: profileId,
      seed: 12345,
      mode: GameMode.duel,
      startedAt: DateTime.now(),
      finishedAt: DateTime.now(),
      questions: const [],
      answers: [
        AnswerRecord(
          level: 1,
          questionId: 'q1',
          selectedIndex: 0,
          outcome: AnswerOutcome.correct,
          timeMs: totalTimeMs,
          lifelineUsed: null,
          pointsEarned: scorePercent,
        ),
      ],
    );
  }

  group('DuelController', () {
    test('full duel flow from setup to finish', () {
      final ctrl = container.read(duelControllerProvider.notifier);

      // 1. Setup
      ctrl.setupDuel('Asep', 'Euis');
      var state = container.read(duelControllerProvider)!;
      expect(state.player1Name, equals('Asep'));
      expect(state.player2Name, equals('Euis'));
      expect(state.phase, equals(DuelPhase.setup));

      // 2. Start Player 1
      ctrl.startPlayer1();
      state = container.read(duelControllerProvider)!;
      expect(state.phase, equals(DuelPhase.player1Playing));

      // 3. Complete Player 1
      final res1 = makeSessionResult(
          profileId: 1, scorePercent: 80, totalTimeMs: 40000);
      ctrl.completePlayer1(res1);
      state = container.read(duelControllerProvider)!;
      expect(state.phase, equals(DuelPhase.handover));
      expect(state.player1Result, equals(res1));

      // 4. Start Player 2
      ctrl.startPlayer2();
      state = container.read(duelControllerProvider)!;
      expect(state.phase, equals(DuelPhase.player2Playing));

      // 5. Complete Player 2
      final res2 = makeSessionResult(
          profileId: 2, scorePercent: 60, totalTimeMs: 50000);
      ctrl.completePlayer2(res2);
      state = container.read(duelControllerProvider)!;
      expect(state.phase, equals(DuelPhase.finished));
      expect(state.player2Result, equals(res2));

      // 6. Winner declaration
      expect(state.winnerName, equals('Asep'));
    });
  });
}
