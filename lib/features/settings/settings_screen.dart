import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/database_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../shared/widgets/audio_settings_sheet.dart';
import '../../shared/widgets/stage_background.dart';
import '../profile/avatar_badge.dart';
import '../profile/profile_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmResetAll(BuildContext context, WidgetRef ref) async {
    final step1 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Semua Data?'),
        content: const Text(
          'Semua profil, riwayat skor, leaderboard, dan lencana di perangkat ini akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Lanjutkan', style: TextStyle(color: ctx.palette.wrong)),
          ),
        ],
      ),
    );
    if (step1 != true || !context.mounted) return;

    final step2 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Terakhir'),
        content: const Text(
          'Tindakan ini tidak dapat dibatalkan. Yakin ingin mereset seluruh data?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ctx.palette.wrong,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Reset Semua'),
          ),
        ],
      ),
    );
    if (step2 != true || !context.mounted) return;

    await ref.read(appDatabaseProvider).clearAllData();
    await ref.read(settingsRepositoryProvider)?.setActiveProfileId(null);
    await ref.read(settingsRepositoryProvider)?.setOnboardingDone(false);
    ref.read(activeProfileProvider.notifier).clear();
    ref.invalidate(allProfilesProvider);

    if (!context.mounted) return;
    context.go('/profile/setup');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final profile = ref.watch(activeProfileProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Pengaturan & Tentang'),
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
                  // Profil aktif
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: p.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: AvatarBadge(
                        index: profile?.avatarIndex ?? 0,
                        size: 46,
                        selected: true,
                      ),
                      title: Text(
                        profile?.name ?? 'Belum ada profil',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text('Ketuk untuk ganti / kelola profil'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/profile'),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Audio, Tema, Cara Main
                  Container(
                    decoration: BoxDecoration(
                      color: p.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.volume_up, color: p.brandPrimary),
                          title: const Text('Pengaturan Audio'),
                          subtitle: const Text('Volume musik latar & SFX'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => showAudioSettingsSheet(context),
                        ),
                        Divider(height: 1, color: p.borderSubtle),
                        SwitchListTile(
                          secondary:
                              Icon(Icons.dark_mode, color: p.accentBrass),
                          title: const Text('Mode Gelap'),
                          subtitle: const Text('Ubah tampilan terang/gelap'),
                          value: isDark,
                          onChanged: (_) =>
                              ref.read(themeModeProvider.notifier).toggle(),
                        ),
                        Divider(height: 1, color: p.borderSubtle),
                        ListTile(
                          leading: Icon(Icons.help_outline,
                              color: p.brandPrimary),
                          title: const Text('Cara Main'),
                          subtitle: const Text('Lihat kembali panduan singkat'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/onboarding'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Reset Data 2 Langkah
                  Container(
                    decoration: BoxDecoration(
                      color: p.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.delete_forever, color: p.wrong),
                      title: Text(
                        'Reset Semua Data',
                        style: TextStyle(
                          color: p.wrong,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text('Konfirmasi 2 langkah'),
                      onTap: () => _confirmResetAll(context, ref),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Tentang & Lisensi (FR-102)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: p.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tentang Kuin', style: AppTextStyles.title(context)),
                        const SizedBox(height: 8),
                        Text(
                          'Kuin: Kuis Seberapa UIN Kamu adalah game kuis offline '
                          'bertema UIN Sunan Gunung Djati Bandung untuk tugas UAS '
                          'mata kuliah Pengembangan Aplikasi Mobile (Flutter).',
                          style: AppTextStyles.body(context),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Sumber Soal: uinsgd.ac.id & dokumen resmi kampus '
                          '(soal berstatus verified: false masih dalam tahap peninjauan).',
                          style: AppTextStyles.body(context),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Lisensi Audio: Seluruh efek suara & musik saat ini '
                          'disintesis orisinal melalui tool/generate_audio.py (CC0) '
                          'dan tidak menggunakan aset berhak cipta Who Wants to Be a Millionaire.',
                          style: AppTextStyles.body(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
