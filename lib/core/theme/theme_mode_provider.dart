import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/repositories_provider.dart';

/// Mode tema aplikasi (default terang). Disimpan di shared_preferences bila tersedia.
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final repo = ref.read(settingsRepositoryProvider);
    if (repo == null) return ThemeMode.light;
    return repo.loadSettings().isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  void setMode(ThemeMode mode) {
    state = mode;
    final repo = ref.read(settingsRepositoryProvider);
    if (repo != null) {
      unawaited(repo.setDarkMode(mode == ThemeMode.dark));
    }
  }

  void toggle() {
    setMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}
