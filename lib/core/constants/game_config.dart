import '../../data/models/question.dart';

/// Semua angka aturan game. Jangan hardcode angka ini di widget.
class GameConfig {
  const GameConfig._();

  static const int totalLevels = 15;
  static const int questionsPerTier = 5;
  static const int questionSeconds = 30;
  static const int warningSeconds = 10;
  static const int dangerSeconds = 5;
  static const int dramaticPauseMs = 2000;
  static const int reducedDramaticPauseMs = 1000;
  static const int maxSameCategoryInRow = 2;

  /// Persentase minimum untuk menampilkan konfeti di layar hasil.
  static const int confettiThresholdPercent = 80;

  /// Volume dasar musik menu & rasio ducking saat jawaban dikunci.
  static const double defaultMusicVolume = 0.60;
  static const double defaultSfxVolume = 0.85;
  static const double bgmDuckFactor = 0.30;

  /// Nilai per level (total 100).
  static const List<int> levelPoints = [
    4, 4, 4, 4, 4, //
    6, 6, 6, 6, 6,
    10, 10, 10, 10, 10,
  ];

  /// Akurasi bantuan "Telepon Senior" per tingkat kesulitan.
  static const Map<Difficulty, double> seniorAccuracy = {
    Difficulty.easy: 0.90,
    Difficulty.medium: 0.75,
    Difficulty.hard: 0.55,
  };

  /// Build rilis hanya boleh memuat soal `verified: true`.
  /// Dimatikan sementara selama prototype (semua soal masih draf).
  static const bool requireVerifiedQuestions = false;

  /// Soal yang dihindari karena baru dilihat (riwayat per profil).
  static const int seenHistorySize = 60;
}
