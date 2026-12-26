import '../../data/models/game_session.dart';
import '../../data/models/question.dart';
import '../../domain/scoring.dart';

enum GamePhase {
  intro,
  presenting,
  answering,
  selected,
  locked,
  phoneCall,
  revealing,
  paused,
  finished,
  error,
}

enum PhoneContact { dosen, senior }

/// State permainan (immutable). Hanya [GameController] yang mengubahnya.
class GameState {
  const GameState({
    required this.phase,
    this.questions = const [],
    this.levelIndex = 0,
    this.selectedIndex,
    this.removed = const {},
    this.fiftyUsed = false,
    this.phoneUsed = false,
    this.answers = const [],
    this.levelLifeline,
    this.phoneMessage,
    this.resumePhase,
    this.errorMessage,
  });

  const GameState.error(String message)
      : this(phase: GamePhase.error, errorMessage: message);

  final GamePhase phase;
  final List<SessionQuestion> questions;

  /// 0-based; level tampil = levelIndex + 1.
  final int levelIndex;
  final int? selectedIndex;
  final Set<int> removed;
  final bool fiftyUsed;
  final bool phoneUsed;
  final List<AnswerRecord> answers;
  final Lifeline? levelLifeline;
  final String? phoneMessage;
  final GamePhase? resumePhase;
  final String? errorMessage;

  int get level => levelIndex + 1;
  SessionQuestion get currentQuestion => questions[levelIndex];
  int get scorePercent => totalPercent(answers);

  /// Catatan level yang sedang diungkap (hanya saat [GamePhase.revealing]).
  AnswerRecord? get currentRecord =>
      answers.length > levelIndex ? answers[levelIndex] : null;

  bool get canUseLifeline =>
      phase == GamePhase.answering || phase == GamePhase.selected;

  GameState copyWith({
    GamePhase? phase,
    int? levelIndex,
    int? selectedIndex,
    bool clearSelected = false,
    Set<int>? removed,
    bool? fiftyUsed,
    bool? phoneUsed,
    List<AnswerRecord>? answers,
    Lifeline? levelLifeline,
    bool clearLifeline = false,
    String? phoneMessage,
    bool clearPhoneMessage = false,
    GamePhase? resumePhase,
    bool clearResume = false,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      questions: questions,
      levelIndex: levelIndex ?? this.levelIndex,
      selectedIndex:
          clearSelected ? null : (selectedIndex ?? this.selectedIndex),
      removed: removed ?? this.removed,
      fiftyUsed: fiftyUsed ?? this.fiftyUsed,
      phoneUsed: phoneUsed ?? this.phoneUsed,
      answers: answers ?? this.answers,
      levelLifeline:
          clearLifeline ? null : (levelLifeline ?? this.levelLifeline),
      phoneMessage:
          clearPhoneMessage ? null : (phoneMessage ?? this.phoneMessage),
      resumePhase: clearResume ? null : (resumePhase ?? this.resumePhase),
      errorMessage: errorMessage,
    );
  }
}
