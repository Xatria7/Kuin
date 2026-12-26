import 'dart:convert';

enum Difficulty { easy, medium, hard }

enum Category { sejarah, fakultas, lokasi, kemahasiswaan, keislaman, sunda }

enum AnswerOutcome { correct, wrong, timeout }

enum Lifeline { fiftyFifty, phoneDosen, phoneSenior }

enum GameMode { solo, duel }

/// Satu soal dari bank soal (`assets/data/questions.json`).
class Question {
  const Question({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.text,
    required this.options,
    required this.answerIndex,
    required this.hint,
    required this.explanation,
    required this.source,
    required this.verified,
    required this.shuffle,
    this.validUntil,
  });

  final String id;
  final Category category;
  final Difficulty difficulty;
  final String text;
  final List<String> options;
  final int answerIndex;
  final String hint;
  final String explanation;
  final String source;
  final bool verified;
  final bool shuffle;
  final String? validUntil;

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      category: Category.values.byName(json['category'] as String),
      difficulty: Difficulty.values.byName(json['difficulty'] as String),
      text: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      answerIndex: json['answerIndex'] as int,
      hint: json['hint'] as String,
      explanation: json['explanation'] as String,
      source: json['source'] as String,
      verified: json['verified'] as bool? ?? false,
      shuffle: json['shuffle'] as bool? ?? true,
      validUntil: json['validUntil'] as String?,
    );
  }

  /// Tahun kedaluwarsa (null jika tidak ada).
  int? get validUntilYear =>
      validUntil == null ? null : int.tryParse(validUntil!.substring(0, 4));
}

/// Soal yang sudah diacak untuk satu sesi.
class SessionQuestion {
  const SessionQuestion({
    required this.source,
    required this.optionOrder,
    required this.level,
  });

  final Question source;

  /// `optionOrder[i]` = indeks opsi asli yang tampil di posisi ke-i.
  final List<int> optionOrder;

  /// 1..15
  final int level;

  List<String> get options => [for (final i in optionOrder) source.options[i]];

  /// Indeks jawaban benar pada urutan yang tampil.
  int get correctIndex => optionOrder.indexOf(source.answerIndex);

  Difficulty get difficulty => source.difficulty;
}

/// Mengurai isi `questions.json` menjadi daftar [Question].
List<Question> parseQuestionBank(String rawJson) {
  final data = jsonDecode(rawJson) as Map<String, dynamic>;
  final list = data['questions'] as List;
  return [
    for (final item in list) Question.fromJson(item as Map<String, dynamic>),
  ];
}
