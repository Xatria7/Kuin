import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/question.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../data/repositories/session_repository.dart';
import '../../shared/widgets/stage_background.dart';
import '../profile/profile_provider.dart';

class ProfileStatsData {
  const ProfileStatsData({
    required this.history,
    required this.highScore,
    required this.averageScore,
    required this.avgTimeSeconds,
    required this.categoryAccuracy,
  });

  final List<LeaderboardEntry> history;
  final int highScore;
  final double averageScore;
  final double avgTimeSeconds;
  final Map<Category, double> categoryAccuracy;
}

final profileStatsProvider =
    FutureProvider.autoDispose<ProfileStatsData>((ref) async {
  final profile = ref.watch(activeProfileProvider);
  if (profile == null) {
    return const ProfileStatsData(
      history: [],
      highScore: 0,
      averageScore: 0,
      avgTimeSeconds: 0,
      categoryAccuracy: {},
    );
  }

  final sessionRepo = ref.watch(sessionRepositoryProvider);
  final history = await sessionRepo.getProfileHistory(profile.id);
  final answers = await sessionRepo.getAllAnswersForProfile(profile.id);
  final bank = await ref.watch(questionBankProvider.future);
  final catById = {for (final q in bank) q.id: q.category};

  final highScore = history.isEmpty
      ? 0
      : history.map((e) => e.scorePercent).reduce((a, b) => a > b ? a : b);
  final avgScore = history.isEmpty
      ? 0.0
      : history.fold<int>(0, (s, e) => s + e.scorePercent) / history.length;
  final avgTimeSec = answers.isEmpty
      ? 0.0
      : (answers.fold<int>(0, (s, a) => s + a.timeMs) / answers.length) / 1000;

  final totalByCat = <Category, int>{};
  final correctByCat = <Category, int>{};
  for (final a in answers) {
    final cat = catById[a.questionId];
    if (cat == null) continue;
    totalByCat[cat] = (totalByCat[cat] ?? 0) + 1;
    if (a.outcome == AnswerOutcome.correct.name) {
      correctByCat[cat] = (correctByCat[cat] ?? 0) + 1;
    }
  }

  final accByCat = <Category, double>{};
  for (final cat in Category.values) {
    final total = totalByCat[cat] ?? 0;
    accByCat[cat] = total == 0 ? 0.0 : (correctByCat[cat] ?? 0) / total;
  }

  return ProfileStatsData(
    history: history,
    highScore: highScore,
    averageScore: avgScore,
    avgTimeSeconds: avgTimeSec,
    categoryAccuracy: accByCat,
  );
});

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  String _categoryLabel(Category cat) => switch (cat) {
        Category.sejarah => 'Sejarah & Profil',
        Category.fakultas => 'Fakultas & Jurusan',
        Category.lokasi => 'Lokasi & Gedung',
        Category.kemahasiswaan => 'Kehidupan Mahasiswa',
        Category.keislaman => 'Keislaman Umum',
        Category.sunda => 'Budaya Sunda / Bandung',
      };

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final statsAsync = ref.watch(profileStatsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Riwayat & Statistik'),
        centerTitle: true,
      ),
      body: StageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: statsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    Center(child: Text('Gagal memuat statistik: $e')),
                data: (data) {
                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Ringkasan 4 Metrik
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.7,
                        children: [
                          _MetricCard(
                            label: 'Total Main',
                            value: '${data.history.length}x',
                            color: p.brandPrimary,
                          ),
                          _MetricCard(
                            label: 'Skor Tertinggi',
                            value: '${data.highScore}%',
                            color: p.accentBrass,
                          ),
                          _MetricCard(
                            label: 'Rata-rata Skor',
                            value: '${data.averageScore.toStringAsFixed(0)}%',
                            color: p.brandPrimary,
                          ),
                          _MetricCard(
                            label: 'Rata-rata Waktu',
                            value: '${data.avgTimeSeconds.toStringAsFixed(1)}s',
                            color: p.accentBrass,
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),
                      Text(
                        'Akurasi per Kategori',
                        style: AppTextStyles.title(context),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.bgSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.borderSubtle),
                        ),
                        child: Column(
                          children: Category.values.map((cat) {
                            final acc = data.categoryAccuracy[cat] ?? 0.0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _categoryLabel(cat),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${(acc * 100).round()}%',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: p.brandPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: acc,
                                      minHeight: 8,
                                      backgroundColor: p.bgSurfaceAlt,
                                      color: p.brandPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 22),
                      Text(
                        'Riwayat Permainan',
                        style: AppTextStyles.title(context),
                      ),
                      const SizedBox(height: 10),
                      if (data.history.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: p.bgSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.borderSubtle),
                          ),
                          child: Text(
                            'Belum ada riwayat sesi. Selesaikan 1 permainan untuk melihat statistikmu!',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(context),
                          ),
                        )
                      else
                        ...data.history.map((entry) {
                          final isDuel = entry.mode == 'duel';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: p.bgSurface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.borderSubtle),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isDuel ? 'Tantang Teman' : 'Main Solo',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${_formatDate(entry.finishedAt)} · ${(entry.totalTimeMs / 1000).toStringAsFixed(1)}s',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${entry.scorePercent}%',
                                  style: TextStyle(
                                    fontFamily: 'serif',
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: p.accentBrass,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: p.textSecondary),
          ),
        ],
      ),
    );
  }
}
