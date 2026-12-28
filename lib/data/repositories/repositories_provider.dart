import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/db/database_provider.dart';
import 'achievement_repository.dart';
import 'profile_repository.dart';
import 'session_repository.dart';
import 'settings_repository.dart';

/// Instance SharedPreferences yang di-override saat startup di main.dart.
/// Null pada unit/widget test yang tidak meng-override provider ini.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final settingsRepositoryProvider = Provider<SettingsRepository?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  if (prefs == null) return null;
  return SettingsRepository(prefs);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final appDb = ref.watch(appDatabaseProvider);
  return ProfileRepository(appDb);
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  final appDb = ref.watch(appDatabaseProvider);
  return SessionRepository(appDb);
});

final achievementRepositoryProvider = Provider<AchievementRepository>((ref) {
  final appDb = ref.watch(appDatabaseProvider);
  return AchievementRepository(appDb);
});
