import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/question.dart';

const questionBankAsset = 'assets/data/questions.json';

/// Memuat & mengurai bank soal sekali, lalu di-cache oleh provider.
final questionBankProvider = FutureProvider<List<Question>>((ref) async {
  final raw = await rootBundle.loadString(questionBankAsset);
  return parseQuestionBank(raw);
});
