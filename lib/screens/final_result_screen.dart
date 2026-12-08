import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'khs_screen.dart';
import 'leaderboard_screen.dart';
import 'stage_intro_screen.dart';

class FinalResultScreen extends StatelessWidget {
  final GameProvider provider;

  const FinalResultScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? KuinColors.darkBrandPrimary
        : KuinColors.lightBrandPrimary;
    final brassColor = isDark
        ? KuinColors.darkAccentBrass
        : KuinColors.lightAccentBrass;
    final brassSoft = isDark
        ? KuinColors.darkAccentBrassSoft
        : KuinColors.lightAccentBrassSoft;
    final bgSurface = isDark
        ? KuinColors.darkBgSurface
        : KuinColors.lightBgSurface;
    final borderSubtle = isDark
        ? KuinColors.darkBorderSubtle
        : KuinColors.lightBorderSubtle;
    final textSecondary = isDark
        ? KuinColors.darkTextSecondary
        : KuinColors.lightTextSecondary;

    final ipk = provider.bestIpk ?? 0.0;
    final predikat = getPredikat(ipk);
    final personality = getPersonality(ipk);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                children: [
                  // Hero Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: bgSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderSubtle),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'INDEKS PRESTASI KUMULATIF',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatIpk(ipk),
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 60,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Stempel Predikat
                        Transform.rotate(
                          angle: -2.5 * math.pi / 180,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: brassSoft,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: brassColor, width: 2.5),
                            ),
                            child: Text(
                              predikat.toUpperCase(),
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: brassColor,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text(
                          personality.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          personality.desc,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Mini Stage Summary
                  Row(
                    children: provider.stageResults.map((r) {
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 8),
                          decoration: BoxDecoration(
                            color: bgSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderSubtle),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${r.stageName} (${r.sks} SKS)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                r.letter,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${r.score}/${r.total} benar',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: brassSoft,
                        foregroundColor: brassColor,
                        side: BorderSide(color: brassColor, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                KhsScreen(provider: provider),
                          ),
                        );
                      },
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: const Text(
                        'Lihat Kartu Hasil Studi (KHS)',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: isDark ? Colors.black : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        provider.startNewGame();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                StageIntroScreen(provider: provider),
                          ),
                        );
                      },
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text(
                        'Main Lagi',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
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
                                      LeaderboardScreen(provider: provider),
                                ),
                              );
                            },
                            icon: const Icon(Icons.leaderboard_outlined,
                                size: 18),
                            label: const Text('Leaderboard',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 48,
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
                              Navigator.popUntil(
                                  context, (route) => route.isFirst);
                            },
                            icon: const Icon(Icons.home_outlined, size: 18),
                            label: const Text('Menu Utama',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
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
}
