import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final int? activeProfileId;
  final double bgmVolume;
  final double sfxVolume;
  final bool bgmEnabled;
  final bool sfxEnabled;
  final bool onboardingDone;
  final bool isDarkMode;

  const AppSettings({
    this.activeProfileId,
    this.bgmVolume = 0.6,
    this.sfxVolume = 0.8,
    this.bgmEnabled = true,
    this.sfxEnabled = true,
    this.onboardingDone = false,
    this.isDarkMode = false,
  });

  AppSettings copyWith({
    int? activeProfileId,
    double? bgmVolume,
    double? sfxVolume,
    bool? bgmEnabled,
    bool? sfxEnabled,
    bool? onboardingDone,
    bool? isDarkMode,
  }) {
    return AppSettings(
      activeProfileId: activeProfileId ?? this.activeProfileId,
      bgmVolume: bgmVolume ?? this.bgmVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}

class SettingsRepository {
  static const String _keyActiveProfile = 'active_profile_id';
  static const String _keyBgmVolume = 'bgm_volume';
  static const String _keySfxVolume = 'sfx_volume';
  static const String _keyBgmEnabled = 'bgm_enabled';
  static const String _keySfxEnabled = 'sfx_enabled';
  static const String _keyOnboardingDone = 'onboarding_done';
  static const String _keyDarkMode = 'dark_mode';

  final SharedPreferences _prefs;

  SettingsRepository(this._prefs);

  AppSettings loadSettings() {
    return AppSettings(
      activeProfileId: _prefs.getInt(_keyActiveProfile),
      bgmVolume: _prefs.getDouble(_keyBgmVolume) ?? 0.6,
      sfxVolume: _prefs.getDouble(_keySfxVolume) ?? 0.8,
      bgmEnabled: _prefs.getBool(_keyBgmEnabled) ?? true,
      sfxEnabled: _prefs.getBool(_keySfxEnabled) ?? true,
      onboardingDone: _prefs.getBool(_keyOnboardingDone) ?? false,
      isDarkMode: _prefs.getBool(_keyDarkMode) ?? false,
    );
  }

  Future<void> setActiveProfileId(int? id) async {
    if (id == null) {
      await _prefs.remove(_keyActiveProfile);
    } else {
      await _prefs.setInt(_keyActiveProfile, id);
    }
  }

  Future<void> setBgmVolume(double volume) async {
    await _prefs.setDouble(_keyBgmVolume, volume);
  }

  Future<void> setSfxVolume(double volume) async {
    await _prefs.setDouble(_keySfxVolume, volume);
  }

  Future<void> setBgmEnabled(bool enabled) async {
    await _prefs.setBool(_keyBgmEnabled, enabled);
  }

  Future<void> setSfxEnabled(bool enabled) async {
    await _prefs.setBool(_keySfxEnabled, enabled);
  }

  Future<void> setOnboardingDone(bool done) async {
    await _prefs.setBool(_keyOnboardingDone, done);
  }

  Future<void> setDarkMode(bool dark) async {
    await _prefs.setBool(_keyDarkMode, dark);
  }
}
