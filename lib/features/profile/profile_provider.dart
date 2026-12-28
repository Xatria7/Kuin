import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/profile.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../data/repositories/settings_repository.dart';

final activeProfileProvider =
    StateNotifierProvider<ActiveProfileNotifier, Profile?>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  final settingsRepo = ref.watch(settingsRepositoryProvider);
  return ActiveProfileNotifier(repo, settingsRepo: settingsRepo);
});

class ActiveProfileNotifier extends StateNotifier<Profile?> {
  final ProfileRepository? _repo;
  final SettingsRepository? _settingsRepo;

  ActiveProfileNotifier(
    this._repo, {
    SettingsRepository? settingsRepo,
    Profile? initialProfile,
  })  : _settingsRepo = settingsRepo,
        super(initialProfile) {
    if (initialProfile == null && _repo != null) {
      _loadSavedOrFirst();
    }
  }

  Future<void> _loadSavedOrFirst() async {
    if (_repo == null) return;
    try {
      final savedId = _settingsRepo?.loadSettings().activeProfileId;
      if (savedId != null) {
        final saved = await _repo!.getProfileById(savedId);
        if (saved != null) {
          state = saved;
          return;
        }
      }
      final profiles = await _repo!.getAllProfiles();
      if (profiles.isNotEmpty) {
        state = profiles.first;
        await _settingsRepo?.setActiveProfileId(profiles.first.id);
      }
    } catch (_) {}
  }

  Future<void> refresh() async {
    await _loadSavedOrFirst();
  }

  Future<void> selectProfile(Profile profile) async {
    state = profile;
    await _settingsRepo?.setActiveProfileId(profile.id);
  }

  Future<Profile?> createAndSelect(String name, int avatarIndex) async {
    if (_repo == null) return null;
    final profile = await _repo!.createProfile(name.trim(), avatarIndex);
    state = profile;
    await _settingsRepo?.setActiveProfileId(profile.id);
    return profile;
  }

  Future<void> updateCurrent(String name, int avatarIndex) async {
    if (state == null || _repo == null) return;
    final updated = state!.copyWith(name: name.trim(), avatarIndex: avatarIndex);
    await _repo!.updateProfile(updated);
    state = updated;
  }

  Future<void> deleteProfile(int id) async {
    if (_repo == null) return;
    await _repo!.deleteProfile(id);
    final remaining = await _repo!.getAllProfiles();
    if (state?.id == id) {
      if (remaining.isNotEmpty) {
        state = remaining.first;
        await _settingsRepo?.setActiveProfileId(remaining.first.id);
      } else {
        state = null;
        await _settingsRepo?.setActiveProfileId(null);
      }
    }
  }

  void clear() {
    state = null;
  }
}

final allProfilesProvider = FutureProvider<List<Profile>>((ref) async {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.getAllProfiles();
});
