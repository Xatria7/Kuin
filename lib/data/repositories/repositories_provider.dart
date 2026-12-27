import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/db/database_provider.dart';
import 'achievement_repository.dart';
import 'profile_repository.dart';
import 'session_repository.dart';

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
