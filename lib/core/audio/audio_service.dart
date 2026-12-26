import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/game_config.dart';
import 'audio_settings.dart';

enum BgmTrack { menu, game }

enum SfxId { lock, correct, wrong, tick, lifeline, ring, win }

/// Kontrak layanan audio agar mudah di-mock / diuji tanpa platform channel.
abstract class AudioService {
  void applySettings(AudioSettings settings);
  Future<void> playBgm(BgmTrack track);
  Future<void> stopBgm();
  Future<void> setDucked(bool ducked);
  Future<void> pauseAll();
  Future<void> resumeBgm();
  Future<void> playSfx(SfxId sfx);
  Future<void> dispose();
}

/// Implementasi tanpa suara untuk unit/widget test.
class NoopAudioService implements AudioService {
  const NoopAudioService();

  @override
  void applySettings(AudioSettings settings) {}

  @override
  Future<void> dispose() async {}

  @override
  Future<void> pauseAll() async {}

  @override
  Future<void> playBgm(BgmTrack track) async {}

  @override
  Future<void> playSfx(SfxId sfx) async {}

  @override
  Future<void> resumeBgm() async {}

  @override
  Future<void> setDucked(bool ducked) async {}

  @override
  Future<void> stopBgm() async {}
}

class AudioPlayersService implements AudioService {
  AudioPlayersService(this._settings) {
    _bgmPlayer.setReleaseMode(ReleaseMode.loop);
  }

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  AudioSettings _settings;
  BgmTrack? _currentTrack;
  bool _ducked = false;
  bool _paused = false;

  static String _bgmAsset(BgmTrack track) => switch (track) {
        BgmTrack.menu => 'audio/bgm_menu.wav',
        BgmTrack.game => 'audio/bgm_game.wav',
      };

  static String _sfxAsset(SfxId sfx) => switch (sfx) {
        SfxId.lock => 'audio/sfx_lock.wav',
        SfxId.correct => 'audio/sfx_correct.wav',
        SfxId.wrong => 'audio/sfx_wrong.wav',
        SfxId.tick => 'audio/sfx_tick.wav',
        SfxId.lifeline => 'audio/sfx_lifeline.wav',
        SfxId.ring => 'audio/sfx_ring.wav',
        SfxId.win => 'audio/sfx_win.wav',
      };

  double get _effectiveBgmVolume {
    if (!_settings.musicEnabled) return 0;
    return _ducked
        ? _settings.musicVolume * GameConfig.bgmDuckFactor
        : _settings.musicVolume;
  }

  @override
  void applySettings(AudioSettings settings) {
    _settings = settings;
    unawaited(_syncBgmVolume());
  }

  Future<void> _syncBgmVolume() async {
    try {
      await _bgmPlayer.setVolume(_effectiveBgmVolume);
      if (!_settings.musicEnabled) {
        await _bgmPlayer.pause();
      } else if (_currentTrack != null && !_paused) {
        await _bgmPlayer.resume();
      }
    } catch (e) {
      debugPrint('AudioService sync error: $e');
    }
  }

  @override
  Future<void> playBgm(BgmTrack track) async {
    _paused = false;
    final changed = _currentTrack != track;
    _currentTrack = track;
    if (!_settings.musicEnabled) {
      try {
        await _bgmPlayer.pause();
      } catch (_) {}
      return;
    }
    try {
      await _bgmPlayer.setVolume(_effectiveBgmVolume);
      if (changed) {
        await _bgmPlayer.play(AssetSource(_bgmAsset(track)));
      } else {
        await _bgmPlayer.resume();
      }
    } catch (e) {
      debugPrint('AudioService playBgm error: $e');
    }
  }

  @override
  Future<void> stopBgm() async {
    _currentTrack = null;
    _ducked = false;
    try {
      await _bgmPlayer.stop();
    } catch (e) {
      debugPrint('AudioService stopBgm error: $e');
    }
  }

  @override
  Future<void> setDucked(bool ducked) async {
    if (_ducked == ducked) return;
    _ducked = ducked;
    await _syncBgmVolume();
  }

  @override
  Future<void> pauseAll() async {
    _paused = true;
    try {
      await _bgmPlayer.pause();
      await _sfxPlayer.stop();
    } catch (e) {
      debugPrint('AudioService pauseAll error: $e');
    }
  }

  @override
  Future<void> resumeBgm() async {
    _paused = false;
    if (!_settings.musicEnabled || _currentTrack == null) return;
    try {
      await _bgmPlayer.setVolume(_effectiveBgmVolume);
      await _bgmPlayer.resume();
    } catch (e) {
      debugPrint('AudioService resumeBgm error: $e');
    }
  }

  @override
  Future<void> playSfx(SfxId sfx) async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.setVolume(_settings.sfxVolume);
      await _sfxPlayer.play(AssetSource(_sfxAsset(sfx)));
    } catch (e) {
      debugPrint('AudioService playSfx error: $e');
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await _bgmPlayer.dispose();
      await _sfxPlayer.dispose();
    } catch (_) {}
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final initial = ref.read(audioSettingsProvider);
  final service = AudioPlayersService(initial);
  ref.listen<AudioSettings>(
    audioSettingsProvider,
    (_, next) => service.applySettings(next),
  );
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});
