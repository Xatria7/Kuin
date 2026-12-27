import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/game_session.dart';
import 'duel_state.dart';

final duelControllerProvider =
    StateNotifierProvider<DuelController, DuelState?>((ref) {
  return DuelController();
});

class DuelController extends StateNotifier<DuelState?> {
  DuelController() : super(null);

  void setupDuel(String player1Name, String player2Name) {
    final seed = Random().nextInt(1000000);
    state = DuelState(
      player1Name: player1Name.trim().isEmpty ? 'Pemain 1' : player1Name.trim(),
      player2Name: player2Name.trim().isEmpty ? 'Pemain 2' : player2Name.trim(),
      seed: seed,
      phase: DuelPhase.setup,
    );
  }

  void startPlayer1() {
    if (state == null) return;
    state = state!.copyWith(phase: DuelPhase.player1Playing);
  }

  void completePlayer1(GameSessionResult result) {
    if (state == null) return;
    state = state!.copyWith(
      player1Result: result,
      phase: DuelPhase.handover,
    );
  }

  void startPlayer2() {
    if (state == null) return;
    state = state!.copyWith(phase: DuelPhase.player2Playing);
  }

  void completePlayer2(GameSessionResult result) {
    if (state == null) return;
    state = state!.copyWith(
      player2Result: result,
      phase: DuelPhase.finished,
    );
  }

  void resetDuel() {
    state = null;
  }
}
