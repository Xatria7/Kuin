import 'package:sqflite/sqflite.dart';
import '../../core/db/app_database.dart';
import '../models/achievement.dart';

class AchievementRepository {
  final AppDatabase _appDb;
  final Map<int, Set<AchievementId>> _memoryUnlocked = {};

  AchievementRepository(this._appDb);

  Future<Set<AchievementId>> getUnlockedAchievements(int profileId) async {
    if (!_appDb.isReady) {
      return _memoryUnlocked[profileId] ?? {};
    }

    final List<Map<String, dynamic>> maps = await _appDb.db.query(
      'ACHIEVEMENTS_UNLOCKED',
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );

    return maps.map((m) {
      final name = m['achievement_id'] as String;
      return AchievementId.values.firstWhere((e) => e.name == name);
    }).toSet();
  }

  Future<void> unlockAchievements(
      int profileId, List<AchievementId> achievementIds) async {
    if (achievementIds.isEmpty) return;

    if (!_appDb.isReady) {
      _memoryUnlocked.putIfAbsent(profileId, () => {}).addAll(achievementIds);
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    await _appDb.db.transaction((txn) async {
      for (var id in achievementIds) {
        await txn.insert(
          'ACHIEVEMENTS_UNLOCKED',
          {
            'profile_id': profileId,
            'achievement_id': id.name,
            'unlocked_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }
}
