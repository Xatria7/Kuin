import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'quiz_screen.dart';

class StageIntroScreen extends StatelessWidget {
  final GameProvider provider;

  const StageIntroScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final stage = provider.currentStage;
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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        title: Text(
          'Stage ${provider.currentStageIndex + 1} dari ${quizStagesData.length}',
          style: TextStyle(fontSize: 14, color: textSecondary),
        ),
        centerTitle: true,
      ),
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
                            stage.difficulty.toUpperCase(),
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
                          stage.name,
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Description
                        Text(
                          stage.description,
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
                              '10',
                              'Soal',
                              bgSurfaceAlt,
                              primaryColor,
                              textSecondary,
                            ),
                            const SizedBox(width: 8),
                            _buildMetaBox(
                              context,
                              '${stage.timePerQuestion} dtk',
                              'Per Soal',
                              bgSurfaceAlt,
                              primaryColor,
                              textSecondary,
                            ),
                            const SizedBox(width: 8),
                            _buildMetaBox(
                              context,
                              '${stage.sks} SKS',
                              'Bobot',
                              bgSurfaceAlt,
                              primaryColor,
                              textSecondary,
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // Start Button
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
                              provider.prepareQuestion();
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      QuizScreen(provider: provider),
                                ),
                              );
                            },
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Mulai Stage Ini',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward),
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
                fontSize: 16,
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
