import 'package:flutter/material.dart';
import '../data/quiz_data.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'leaderboard_screen.dart';
import 'settings_screen.dart';
import 'stage_intro_screen.dart';

class HomeScreen extends StatelessWidget {
  final GameProvider provider;

  const HomeScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = isDark
        ? KuinColors.darkBrandPrimary
        : KuinColors.lightBrandPrimary;
    final primarySoft = isDark
        ? KuinColors.darkBrandPrimarySoft
        : KuinColors.lightBrandPrimarySoft;
    final brassColor = isDark
        ? KuinColors.darkAccentBrass
        : KuinColors.lightAccentBrass;
    final bgSurface = isDark
        ? KuinColors.darkBgSurface
        : KuinColors.lightBgSurface;
    final bgSurfaceAlt = isDark
        ? KuinColors.darkBgSurfaceAlt
        : KuinColors.lightBgSurfaceAlt;
    final borderSubtle = isDark
        ? KuinColors.darkBorderSubtle
        : KuinColors.lightBorderSubtle;
    final textSecondary = isDark
        ? KuinColors.darkTextSecondary
        : KuinColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // Emblem
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.school_outlined,
                            size: 18, color: primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'EDISI KAMPUS UIN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title Block
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 56,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                        color: primaryColor,
                      ),
                      children: [
                        const TextSpan(text: 'Kuin'),
                        TextSpan(
                          text: '.',
                          style: TextStyle(color: brassColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kuis Seberapa UIN Kamu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Uji insting anak UIN-mu lewat 30 soal seputar sejarah, istilah akademik, budaya ormawa, sampai drama KRS & munaqasyah.',
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Player Pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderSubtle),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mahasiswa',
                              style: TextStyle(
                                  fontSize: 12, color: textSecondary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              provider.playerName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'IPK Terbaik',
                              style: TextStyle(
                                  fontSize: 12, color: textSecondary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              provider.bestIpk != null
                                  ? formatIpk(provider.bestIpk!)
                                  : '—',
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Actions
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: isDark ? Colors.black : Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        provider.startNewGame();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                StageIntroScreen(provider: provider),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 28),
                      label: const Text(
                        'Mulai Kuis (Play)',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: bgSurface,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onSurface,
                              side: BorderSide(color: borderSubtle),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LeaderboardScreen(
                                      provider: provider),
                                ),
                              );
                            },
                            icon: const Icon(Icons.leaderboard_outlined,
                                size: 20),
                            label: const Text('Leaderboard',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: bgSurface,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onSurface,
                              side: BorderSide(color: borderSubtle),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      SettingsScreen(provider: provider),
                                ),
                              );
                            },
                            icon: const Icon(Icons.tune_outlined, size: 20),
                            label: const Text('Setting',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Stage Preview Strip
                  Row(
                    children: [
                      _buildStageChip(context, 'STAGE 1', 'Maba',
                          '2 SKS · 20 dtk', bgSurfaceAlt, primaryColor),
                      const SizedBox(width: 8),
                      _buildStageChip(context, 'STAGE 2', 'Aktif',
                          '3 SKS · 15 dtk', bgSurfaceAlt, primaryColor),
                      const SizedBox(width: 8),
                      _buildStageChip(context, 'STAGE 3', 'Abadi',
                          '4 SKS · 10 dtk', bgSurfaceAlt, primaryColor),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStageChip(BuildContext context, String num, String name,
      String sks, Color bg, Color primary) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              num,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sks,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
