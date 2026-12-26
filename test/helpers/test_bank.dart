import 'package:kuin/data/models/question.dart';

/// Bank soal sintetis (10 soal per tingkat, semua kategori tercampur).
List<Question> testBank({int perTier = 10}) {
  var n = 0;
  return [
    for (final d in Difficulty.values)
      for (var i = 0; i < perTier; i++)
        Question(
          id: '${d.name}-${n++}',
          category: Category.values[i % Category.values.length],
          difficulty: d,
          text: 'Pertanyaan nomor $n?',
          options: ['Opsi $n-a', 'Opsi $n-b', 'Opsi $n-c', 'Opsi $n-d'],
          answerIndex: i % 4,
          hint: 'Petunjuk $n',
          explanation: 'Penjelasan $n',
          source: 'https://uinsgd.ac.id',
          verified: true,
          shuffle: true,
        ),
  ];
}
