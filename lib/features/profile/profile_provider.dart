import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/profile.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/repositories_provider.dart';

final activeProfileProvider =
    StateNotifierProvider<ActiveProfileNotifier, Profile?>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return ActiveProfileNotifier(repo);
});

class ActiveProfileNotifier extends StateNotifier<Profile?> {
  final ProfileRepository? _repo;

  ActiveProfileNotifier(this._repo, {Profile? initialProfile})
      : super(initialProfile) {
    if (initialProfile == null && _repo != null) {
      _loadDefaultOrFirst();
    }
  }

  Future<void> _loadDefaultOrFirst() async {
    if (_repo == null) return;
    try {
      final profiles = await _repo!.getAllProfiles();
      if (profiles.isNotEmpty) {
        state = profiles.first;
      } else {
        // Create default profile if none exists
        final newProfile = await _repo!.createProfile('Mahasiswa Baru', 0);
        state = newProfile;
      }
    } catch (_) {}
  }

  Future<void> selectProfile(Profile profile) async {
    state = profile;
  }

  Future<Profile?> createAndSelect(String name, int avatarIndex) async {
    if (_repo == null) return null;
    final profile = await _repo!.createProfile(name, avatarIndex);
    state = profile;
    return profile;
  }

  Future<void> updateCurrent(String name, int avatarIndex) async {
    if (state == null || _repo == null) return;
    final updated = state!.copyWith(name: name, avatarIndex: avatarIndex);
    await _repo!.updateProfile(updated);
    state = updated;
  }
}

final allProfilesProvider = FutureProvider<List<Profile>>((ref) async {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.getAllProfiles();
});
