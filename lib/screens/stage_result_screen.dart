import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'final_result_screen.dart';
import 'stage_intro_screen.dart';

class StageResultScreen extends StatelessWidget {
  final GameProvider provider;

  const StageResultScreen({super.key, required this.provider});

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
    final bgSurfaceAlt = isDark
        ? KuinColors.darkBgSurfaceAlt
        : KuinColors.lightBgSurfaceAlt;
    final borderSubtle = isDark
        ? KuinColors.darkBorderSubtle
        : KuinColors.lightBorderSubtle;
    final textSecondary = isDark
        ? KuinColors.darkTextSecondary
        : KuinColors.lightTextSecondary;

    final result = provider.stageResults.last;
    final isFinalStage =
        provider.currentStageIndex >= quizStagesData.length - 1;

    String quip = 'Lumayan buat pemanasan semester awal.';
    if (result.score >= 8) {
      quip = 'Mantap betul, aura mahasiswa teladan udah kelihatan!';
    } else if (result.score >= 5) {
      quip = 'Lumayan aman, masih bisa ngejar di stage berikutnya.';
    } else {
      quip = 'Waduh, kayaknya butuh ngopi bareng kating dulu nih.';
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                        // Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: brassSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'SELESAI STAGE ${provider.currentStageIndex + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: brassColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Title
                        Text(
                          '${result.stageName} Tuntas!',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Quip
                        Text(
                          quip,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: textSecondary,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Meta Grid
                        Row(
                          children: [
                            _buildMetaBox(
                              context,
                              '${result.score}/${result.total}',
                              'Benar',
                              bgSurfaceAlt,
                              primaryColor,
                              textSecondary,
                            ),
                            const SizedBox(width: 8),
                            _buildMetaBox(
                              context,
                              result.letter,
                              'Nilai Huruf',
                              bgSurfaceAlt,
                              primaryColor,
                              textSecondary,
                            ),
                            const SizedBox(width: 8),
                            _buildMetaBox(
                              context,
                              result.mutu.toStringAsFixed(1).replaceAll('.', ','),
                              'Bobot Mutu',
                              bgSurfaceAlt,
                              primaryColor,
                              textSecondary,
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor:
                                  isDark ? Colors.black : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              final hasMore = provider.advanceToNextStage();
                              if (hasMore) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        StageIntroScreen(provider: provider),
                                  ),
                                );
                              } else {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        FinalResultScreen(provider: provider),
                                  ),
                                );
                              }
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  isFinalStage
                                      ? 'Lihat IPK & Predikat Akhir'
                                      : 'Lanjut ke Stage ${provider.currentStageIndex + 2}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward),
                              ],
                            ),
                          ),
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

  Widget _buildMetaBox(BuildContext context, String title, String subtitle,
      Color bg, Color primary, Color secondary) {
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
              title,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: secondary),
            ),
          ],
        ),
      ),
    );
  }
}
