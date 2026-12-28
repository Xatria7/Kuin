import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/game_config.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/question.dart';
import '../../domain/scoring.dart';
import 'duel_controller.dart';

class DuelCompareScreen extends ConsumerWidget {
  const DuelCompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final duelState = ref.watch(duelControllerProvider);

    if (duelState == null ||
        duelState.player1Result == null ||
        duelState.player2Result == null) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => context.go('/'),
            child: const Text('Kembali ke Beranda'),
          ),
        ),
      );
    }

    final p1 = duelState.player1Result!;
    final p2 = duelState.player2Result!;
    final winner = duelState.winnerName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Duel 2 Pemain'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Winner Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.accentBrassSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: palette.accentBrass, width: 2),
                  ),
                  child: Column(
                    children: [
                      Transform.rotate(
                        angle: -2.5 * math.pi / 180,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: palette.accentBrass,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'JUARA TONGKRONGAN 🏆',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        winner ?? 'Seri!',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pemenang ditentukan berdasarkan skor tertinggi dan total waktu menjawab tercepat!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Side-by-Side Comparison
                Row(
                  children: [
                    // Player 1 Card
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: palette.bgSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: winner == duelState.player1Name
                                ? palette.accentBrass
                                : palette.borderSubtle,
                            width: winner == duelState.player1Name ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              duelState.player1Name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${p1.scorePercent}%',
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: palette.brandPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${(p1.totalTimeMs / 1000).toStringAsFixed(1)}s',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              titleFor(p1.scorePercent).title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: palette.accentBrass,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Player 2 Card
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: palette.bgSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: winner == duelState.player2Name
                                ? palette.accentBrass
                                : palette.borderSubtle,
                            width: winner == duelState.player2Name ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              duelState.player2Name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${p2.scorePercent}%',
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: palette.brandPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${(p2.totalTimeMs / 1000).toStringAsFixed(1)}s',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              titleFor(p2.scorePercent).title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: palette.accentBrass,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Breakdown Table Header
                Text(
                  'Perbandingan 15 Level Soal',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                // Table
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.bgSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.borderSubtle),
                  ),
                  child: Column(
                    children: List.generate(GameConfig.totalLevels, (idx) {
                      final lvl = idx + 1;
                      final a1 = p1.answers.length > idx ? p1.answers[idx] : null;
                      final a2 = p2.answers.length > idx ? p2.answers[idx] : null;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Level $lvl',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.textSecondary,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  a1?.outcome == AnswerOutcome.correct
                                      ? '✓ (${(a1!.timeMs / 1000).toStringAsFixed(1)}s)'
                                      : '✗',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: a1?.outcome == AnswerOutcome.correct
                                        ? palette.correct
                                        : palette.wrong,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                const Text('vs', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                const SizedBox(width: 16),
                                Text(
                                  a2?.outcome == AnswerOutcome.correct
                                      ? '✓ (${(a2!.timeMs / 1000).toStringAsFixed(1)}s)'
                                      : '✗',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: a2?.outcome == AnswerOutcome.correct
                                        ? palette.correct
                                        : palette.wrong,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 24),

                // Buttons
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.brandPrimary,
                      foregroundColor: palette.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      context.pushReplacement('/duel/setup');
                    },
                    icon: const Icon(Icons.replay),
                    label: const Text('Main Duel Lagi',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.textPrimary,
                      side: BorderSide(color: palette.borderSubtle),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      ref.read(duelControllerProvider.notifier).resetDuel();
                      context.go('/');
                    },
                    child: const Text('Kembali ke Beranda',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
