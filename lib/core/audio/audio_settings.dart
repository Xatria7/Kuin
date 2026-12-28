import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/repositories_provider.dart';
import '../constants/game_config.dart';

@immutable
class AudioSettings {
  const AudioSettings({
    this.musicEnabled = true,
    this.sfxEnabled = true,
    this.musicVolume = GameConfig.defaultMusicVolume,
    this.sfxVolume = GameConfig.defaultSfxVolume,
  });

  final bool musicEnabled;
  final bool sfxEnabled;
  final double musicVolume;
  final double sfxVolume;

  AudioSettings copyWith({
    bool? musicEnabled,
    bool? sfxEnabled,
    double? musicVolume,
    double? sfxVolume,
  }) {
    return AudioSettings(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      musicVolume: (musicVolume ?? this.musicVolume).clamp(0.0, 1.0),
      sfxVolume: (sfxVolume ?? this.sfxVolume).clamp(0.0, 1.0),
    );
  }
}

/// Pengaturan audio persisten via [SettingsRepository] (fallback ke memori saat test).
final audioSettingsProvider =
    NotifierProvider<AudioSettingsController, AudioSettings>(
  AudioSettingsController.new,
);

class AudioSettingsController extends Notifier<AudioSettings> {
  @override
  AudioSettings build() {
    final repo = ref.read(settingsRepositoryProvider);
    if (repo == null) return const AudioSettings();
    final saved = repo.loadSettings();
    return AudioSettings(
      musicEnabled: saved.bgmEnabled,
      sfxEnabled: saved.sfxEnabled,
      musicVolume: saved.bgmVolume,
      sfxVolume: saved.sfxVolume,
    );
  }

  void setMusicEnabled(bool value) {
    state = state.copyWith(musicEnabled: value);
    final repo = ref.read(settingsRepositoryProvider);
    if (repo != null) unawaited(repo.setBgmEnabled(value));
  }

  void setSfxEnabled(bool value) {
    state = state.copyWith(sfxEnabled: value);
    final repo = ref.read(settingsRepositoryProvider);
    if (repo != null) unawaited(repo.setSfxEnabled(value));
  }

  void setMusicVolume(double value) {
    state = state.copyWith(musicVolume: value);
    final repo = ref.read(settingsRepositoryProvider);
    if (repo != null) unawaited(repo.setBgmVolume(state.musicVolume));
  }

  void setSfxVolume(double value) {
    state = state.copyWith(sfxVolume: value);
    final repo = ref.read(settingsRepositoryProvider);
    if (repo != null) unawaited(repo.setSfxVolume(state.sfxVolume));
  }
}
