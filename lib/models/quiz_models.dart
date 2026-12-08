class Question {
  final String q;
  final List<String> options;
  final int correct;
  final String explain;

  const Question({
    required this.q,
    required this.options,
    required this.correct,
    required this.explain,
  });
}

class QuizStage {
  final String id;
  final String name;
  final String difficulty;
  final int sks;
  final int timePerQuestion;
  final String description;
  final List<Question> questions;

  const QuizStage({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.sks,
    required this.timePerQuestion,
    required this.description,
    required this.questions,
  });
}

class StageResult {
  final String stageName;
  final int sks;
  final int score;
  final int total;
  final String letter;
  final double mutu;

  const StageResult({
    required this.stageName,
    required this.sks,
    required this.score,
    required this.total,
    required this.letter,
    required this.mutu,
  });
}

class LeaderboardItem {
  final String name;
  final double ipk;
  final String predikat;
  final bool isMe;

  const LeaderboardItem({
    required this.name,
    required this.ipk,
    required this.predikat,
    this.isMe = false,
  });

  LeaderboardItem copyWith({
    String? name,
    double? ipk,
    String? predikat,
    bool? isMe,
  }) {
    return LeaderboardItem(
      name: name ?? this.name,
      ipk: ipk ?? this.ipk,
      predikat: predikat ?? this.predikat,
      isMe: isMe ?? this.isMe,
    );
  }
}

class Personality {
  final String title;
  final String desc;

  const Personality({
    required this.title,
    required this.desc,
  });
}
