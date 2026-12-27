import '../../core/db/app_database.dart';
import '../models/profile.dart';

class ProfileRepository {
  final AppDatabase _appDb;
  final List<Profile> _memoryProfiles = [];

  ProfileRepository(this._appDb);

  Future<List<Profile>> getAllProfiles() async {
    if (!_appDb.isReady) {
      return List.unmodifiable(_memoryProfiles);
    }
    final List<Map<String, dynamic>> maps =
        await _appDb.db.query('PROFILES', orderBy: 'created_at ASC');
    return maps.map((map) => Profile.fromMap(map)).toList();
  }

  Future<Profile?> getProfileById(int id) async {
    if (!_appDb.isReady) {
      final index = _memoryProfiles.indexWhere((p) => p.id == id);
      return index != -1 ? _memoryProfiles[index] : null;
    }
    final List<Map<String, dynamic>> maps = await _appDb.db.query(
      'PROFILES',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Profile.fromMap(maps.first);
  }

  Future<Profile> createProfile(String name, int avatarIndex) async {
    final profile = Profile(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name,
      avatarIndex: avatarIndex,
      createdAt: DateTime.now(),
    );
    if (!_appDb.isReady) {
      _memoryProfiles.add(profile);
      return profile;
    }
    final id = await _appDb.db.insert('PROFILES', profile.toMap());
    return profile.copyWith(id: id);
  }

  Future<void> updateProfile(Profile profile) async {
    if (!_appDb.isReady) {
      final idx = _memoryProfiles.indexWhere((p) => p.id == profile.id);
      if (idx != -1) _memoryProfiles[idx] = profile;
      return;
    }
    await _appDb.db.update(
      'PROFILES',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> deleteProfile(int id) async {
    if (!_appDb.isReady) {
      _memoryProfiles.removeWhere((p) => p.id == id);
      return;
    }
    await _appDb.db.delete(
      'PROFILES',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
