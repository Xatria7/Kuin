import 'dart:io';

import 'package:kuin/data/question_validator.dart';

/// Validasi bank soal: `dart run tool/validate_questions.dart [path]`
void main(List<String> args) {
  final path = args.isNotEmpty ? args.first : 'assets/data/questions.json';
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('File tidak ditemukan: $path');
    exit(2);
  }
  final errors = validateQuestionBank(file.readAsStringSync());
  if (errors.isEmpty) {
    stdout.writeln('OK: bank soal valid ($path).');
    return;
  }
  stderr.writeln('Ditemukan ${errors.length} masalah:');
  for (final e in errors) {
    stderr.writeln(' - $e');
  }
  exit(1);
}
