import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../data/repositories/session_repository.dart';
import '../../domain/scoring.dart';
import '../../shared/widgets/stage_background.dart';
import '../profile/avatar_badge.dart';
import '../profile/profile_provider.dart';

final leaderboardFilterMineProvider = StateProvider<bool>((ref) => false);

final leaderboardProvider =
    FutureProvider.autoDispose<List<LeaderboardEntry>>((ref) async {
  final mineOnly = ref.watch(leaderboardFilterMineProvider);
  final activeProfile = ref.watch(activeProfileProvider);
  final repo = ref.watch(sessionRepositoryProvider);
  if (mineOnly && activeProfile == null) return const [];
  return repo.getTopLeaderboard(
    limit: 10,
    profileId: mineOnly ? activeProfile?.id : null,
  );
});

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final mineOnly = ref.watch(leaderboardFilterMineProvider);
    final entriesAsync = ref.watch(leaderboardProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Leaderboard Lokal'),
        centerTitle: true,
      ),
      body: StageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Semua Profil')),
                            selected: !mineOnly,
                            onSelected: (_) => ref
                                .read(leaderboardFilterMineProvider.notifier)
                                .state = false,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Profil Saya')),
                            selected: mineOnly,
                            onSelected: (_) => ref
                                .read(leaderboardFilterMineProvider.notifier)
                                .state = true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: entriesAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) =>
                          Center(child: Text('Gagal memuat peringkat: $e')),
                      data: (entries) {
                        if (entries.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'Belum ada skor solo tercatat. Yuk main dulu!',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body(context),
                              ),
                            ),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: entries.length,
                          itemBuilder: (context, idx) {
                            final e = entries[idx];
                            final rank = idx + 1;
                            final isTop3 = rank <= 3;
                            final title = titleFor(e.scorePercent).title;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isTop3
                                    ? p.accentBrassSoft
                                    : p.bgSurface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isTop3
                                      ? p.accentBrass
                                      : p.borderSubtle,
                                  width: isTop3 ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 28,
                                    child: Text(
                                      '#$rank',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        color: isTop3
                                            ? p.accentBrass
                                            : p.textSecondary,
                                      ),
                                    ),
                                  ),
                                  AvatarBadge(index: e.avatarIndex, size: 40),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          e.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '$title · ${_formatDate(e.finishedAt)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: p.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${e.scorePercent}%',
                                        style: TextStyle(
                                          fontFamily: 'serif',
                                          fontWeight: FontWeight.w800,
                                          fontSize: 18,
                                          color: p.brandPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${(e.totalTimeMs / 1000).toStringAsFixed(1)}s',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: p.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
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
