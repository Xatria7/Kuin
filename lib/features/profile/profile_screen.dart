import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/profile.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../shared/widgets/kuin_button.dart';
import '../../shared/widgets/stage_background.dart';
import 'avatar_badge.dart';
import 'profile_provider.dart';

/// Layar buat / pilih / edit / hapus profil lokal (PRD FR-01–FR-03).
/// Jika [isInitialSetup] bernilai true, setelah membuat profil akan lanjut
/// ke halaman Cara Main (onboarding).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.isInitialSetup = false});

  final bool isInitialSetup;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int _selectedAvatar = 0;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(activeProfileProvider.notifier)
          .createAndSelect(_nameController.text.trim(), _selectedAvatar);
      ref.invalidate(allProfilesProvider);
      _nameController.clear();
      if (!mounted) return;
      if (widget.isInitialSetup) {
        final settings = ref.read(settingsRepositoryProvider)?.loadSettings();
        if (settings?.onboardingDone ?? false) {
          context.go('/');
        } else {
          context.go('/onboarding');
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showEditDialog(Profile profile) async {
    final controller = TextEditingController(text: profile.name);
    var avatar = profile.avatarIndex;
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final p = ctx.palette;
          return AlertDialog(
            title: const Text('Edit Profil'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: controller,
                      maxLength: 20,
                      decoration: const InputDecoration(
                        labelText: 'Nama Profil',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validateName,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(ProfileAvatars.count, (idx) {
                        return GestureDetector(
                          onTap: () => setDialogState(() => avatar = idx),
                          child: AvatarBadge(
                            index: idx,
                            size: 44,
                            selected: avatar == idx,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ProfileAvatars.labelFor(avatar),
                      style: TextStyle(fontSize: 12, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    Navigator.pop(ctx, true);
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true && mounted) {
      await ref
          .read(activeProfileProvider.notifier)
          .selectProfile(profile);
      await ref
          .read(activeProfileProvider.notifier)
          .updateCurrent(controller.text.trim(), avatar);
      ref.invalidate(allProfilesProvider);
    }
    controller.dispose();
  }

  Future<void> _confirmDelete(Profile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Profil?'),
        content: Text(
          'Profil "${profile.name}" akan dihapus dari daftar profil perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Hapus',
              style: TextStyle(color: ctx.palette.wrong),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(activeProfileProvider.notifier).deleteProfile(profile.id);
      ref.invalidate(allProfilesProvider);
    }
  }

  String? _validateName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length < 3) return 'Minimal 3 karakter';
    if (trimmed.length > 20) return 'Maksimal 20 karakter';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeProfile = ref.watch(activeProfileProvider);
    final profilesAsync = ref.watch(allProfilesProvider);

    return Scaffold(
      appBar: widget.isInitialSetup
          ? null
          : AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
              title: const Text('Kelola Profil'),
              centerTitle: true,
            ),
      body: StageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (widget.isInitialSetup) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Buat Profil Pertamamu',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.display(context, size: 28),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Skor, riwayat, dan lencana kamu akan tersimpan lokal di perangkat ini.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(context),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Form Buat Profil Baru
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: p.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profil Baru',
                            style: AppTextStyles.title(context),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _nameController,
                            maxLength: 20,
                            decoration: InputDecoration(
                              hintText: 'Masukkan nama (3–20 karakter)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: _validateName,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Pilih Avatar',
                            style: AppTextStyles.label(context),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: List.generate(ProfileAvatars.count, (i) {
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedAvatar = i),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AvatarBadge(
                                      index: i,
                                      size: 48,
                                      selected: _selectedAvatar == i,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      ProfileAvatars.labelFor(i),
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: _selectedAvatar == i
                                            ? p.accentBrass
                                            : p.textSecondary,
                                        fontWeight: _selectedAvatar == i
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 18),
                          KuinButton(
                            label: _saving ? 'Menyimpan…' : 'Simpan & Gunakan',
                            icon: Icons.check_rounded,
                            onPressed: _saving ? null : _createProfile,
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (!widget.isInitialSetup) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Daftar Profil Tersimpan',
                      style: AppTextStyles.title(context),
                    ),
                    const SizedBox(height: 10),
                    profilesAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Text('Gagal memuat profil: $e'),
                      data: (profiles) {
                        if (profiles.isEmpty) {
                          return Text(
                            'Belum ada profil tersimpan.',
                            style: AppTextStyles.body(context),
                          );
                        }
                        return Column(
                          children: profiles.map((profile) {
                            final isActive = activeProfile?.id == profile.id;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? p.brandPrimarySoft
                                    : p.bgSurface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isActive
                                      ? p.brandPrimary
                                      : p.borderSubtle,
                                  width: isActive ? 1.8 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  AvatarBadge(
                                    index: profile.avatarIndex,
                                    size: 44,
                                    selected: isActive,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () async {
                                        await ref
                                            .read(
                                                activeProfileProvider.notifier)
                                            .selectProfile(profile);
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            profile.name,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: p.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            isActive
                                                ? 'Profil Aktif'
                                                : 'Ketuk untuk memakai',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isActive
                                                  ? p.brandPrimary
                                                  : p.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit',
                                    icon: Icon(Icons.edit_outlined,
                                        color: p.textSecondary),
                                    onPressed: () => _showEditDialog(profile),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus',
                                    icon: Icon(Icons.delete_outline,
                                        color: p.wrong),
                                    onPressed: () => _confirmDelete(profile),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
