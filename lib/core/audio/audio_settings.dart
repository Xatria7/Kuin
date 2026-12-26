import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Pengaturan audio sementara di memori (akan disimpan di `shared_preferences` pada M3).
final audioSettingsProvider =
    NotifierProvider<AudioSettingsController, AudioSettings>(
  AudioSettingsController.new,
);

class AudioSettingsController extends Notifier<AudioSettings> {
  @override
  AudioSettings build() => const AudioSettings();

  void setMusicEnabled(bool value) =>
      state = state.copyWith(musicEnabled: value);

  void setSfxEnabled(bool value) => state = state.copyWith(sfxEnabled: value);

  void setMusicVolume(double value) =>
      state = state.copyWith(musicVolume: value);

  void setSfxVolume(double value) => state = state.copyWith(sfxVolume: value);
}
