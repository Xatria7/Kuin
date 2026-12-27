import '../../data/models/game_session.dart';

enum DuelPhase { setup, player1Playing, handover, player2Playing, finished }

class DuelState {
  final String player1Name;
  final String player2Name;
  final int seed;
  final DuelPhase phase;
  final GameSessionResult? player1Result;
  final GameSessionResult? player2Result;

  const DuelState({
    required this.player1Name,
    required this.player2Name,
    required this.seed,
    required this.phase,
    this.player1Result,
    this.player2Result,
  });

  DuelState copyWith({
    String? player1Name,
    String? player2Name,
    int? seed,
    DuelPhase? phase,
    GameSessionResult? player1Result,
    GameSessionResult? player2Result,
  }) {
    return DuelState(
      player1Name: player1Name ?? this.player1Name,
      player2Name: player2Name ?? this.player2Name,
      seed: seed ?? this.seed,
      phase: phase ?? this.phase,
      player1Result: player1Result ?? this.player1Result,
      player2Result: player2Result ?? this.player2Result,
    );
  }

  String? get winnerName {
    if (player1Result == null || player2Result == null) return null;
    final p1Score = player1Result!.scorePercent;
    final p2Score = player2Result!.scorePercent;

    if (p1Score > p2Score) return player1Name;
    if (p2Score > p1Score) return player2Name;

    // Tie breaker by time (faster time wins)
    if (player1Result!.totalTimeMs < player2Result!.totalTimeMs) {
      return player1Name;
    }
    if (player2Result!.totalTimeMs < player1Result!.totalTimeMs) {
      return player2Name;
    }
    return 'Seri! Dua-duanya Hebat';
  }
}
