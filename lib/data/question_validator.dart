import 'dart:convert';

import 'models/question.dart';

/// Validasi bank soal (design.md §B3). Dart murni agar bisa dipakai CLI & test.
/// Mengembalikan daftar pesan error; kosong berarti valid.
List<String> validateQuestionBank(String rawJson) {
  final errors = <String>[];
  final dynamic decoded;
  try {
    decoded = jsonDecode(rawJson);
  } catch (e) {
    return ['JSON tidak valid: $e'];
  }
  if (decoded is! Map || decoded['questions'] is! List) {
    return ['Struktur salah: butuh objek dengan array "questions".'];
  }

  const prefixes = {
    'sejarah': 'sej',
    'fakultas': 'fak',
    'lokasi': 'lok',
    'kemahasiswaan': 'mhs',
    'keislaman': 'isl',
    'sunda': 'snd',
  };
  final ids = <String>{};

  for (final raw in decoded['questions'] as List) {
    if (raw is! Map) {
      errors.add('Entri soal bukan objek.');
      continue;
    }
    final id = raw['id']?.toString() ?? '(tanpa id)';
    void err(String m) => errors.add('[$id] $m');

    if (!ids.add(id)) err('id duplikat.');

    final category = raw['category'];
    if (!prefixes.containsKey(category)) {
      err('category tidak valid: $category');
    } else if (!RegExp('^${prefixes[category]}-\\d{3}\$').hasMatch(id)) {
      err('format id harus ${prefixes[category]}-NNN.');
    }

    if (!Difficulty.values.any((d) => d.name == raw['difficulty'])) {
      err('difficulty tidak valid: ${raw['difficulty']}');
    }

    final text = raw['question'];
    if (text is! String || text.trim().isEmpty) {
      err('question kosong.');
    } else if (text.length > 120) {
      err('question > 120 karakter (${text.length}).');
    }

    final options = raw['options'];
    String? correct;
    if (options is! List || options.length != 4) {
      err('options harus tepat 4.');
    } else {
      if (options.toSet().length != 4) err('options harus unik.');
      for (final o in options) {
        if (o is! String || o.trim().isEmpty) {
          err('opsi kosong.');
        } else if (o.length > 40) {
          err('opsi > 40 karakter: "$o"');
        }
      }
      final idx = raw['answerIndex'];
      if (idx is! int || idx < 0 || idx > 3) {
        err('answerIndex harus 0–3.');
      } else {
        correct = options[idx]?.toString();
      }
    }

    final hint = raw['hint'];
    if (hint is! String || hint.trim().isEmpty) {
      err('hint wajib.');
    } else if (correct != null &&
        hint.toLowerCase().contains(correct.toLowerCase())) {
      err('hint memuat teks jawaban benar.');
    }

    final explanation = raw['explanation'];
    if (explanation is! String || explanation.trim().isEmpty) {
      err('explanation wajib.');
    }
    final source = raw['source'];
    if (source is! String || source.trim().isEmpty) err('source wajib.');
    if (raw['verified'] is! bool) err('verified harus bool.');
    if (raw['shuffle'] != null && raw['shuffle'] is! bool) {
      err('shuffle harus bool.');
    }
    final until = raw['validUntil'];
    if (until != null &&
        (until is! String || !RegExp(r'^\d{4}').hasMatch(until))) {
      err('validUntil harus string diawali tahun (mis. "2027").');
    }
  }
  return errors;
}
