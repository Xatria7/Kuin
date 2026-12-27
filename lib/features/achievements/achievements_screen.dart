import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/achievements.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/achievement.dart';
import '../../data/repositories/repositories_provider.dart';
import '../profile/profile_provider.dart';

final unlockedAchievementsProvider =
    FutureProvider<Set<AchievementId>>((ref) async {
  final activeProfile = ref.watch(activeProfileProvider);
  if (activeProfile == null) return {};
  final repo = ref.watch(achievementRepositoryProvider);
  return repo.getUnlockedAchievements(activeProfile.id);
});

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'school':
        return Icons.school;
      case 'emoji_events':
        return Icons.emoji_events;
      case 'psychology':
        return Icons.psychology;
      case 'bolt':
        return Icons.bolt;
      case 'workspace_premium':
        return Icons.workspace_premium;
      case 'mosque':
        return Icons.mosque;
      case 'nature_people':
        return Icons.nature_people;
      case 'menu_book':
        return Icons.menu_book;
      case 'auto_stories':
        return Icons.auto_stories;
      case 'sports_kabaddi':
        return Icons.sports_kabaddi;
      default:
        return Icons.star;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final unlockedAsync = ref.watch(unlockedAchievementsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Galeri Lencana'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: unlockedAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) =>
                  Center(child: Text('Gagal memuat lencana: $err')),
              data: (unlockedSet) {
                final totalUnlocked = unlockedSet.length;
                final totalAchievements = allAchievements.length;

                return ListView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  children: [
                    // Header Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.accentBrassSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: palette.accentBrass, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.military_tech,
                              size: 40, color: palette.accentBrass),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PENCAPAIAN KAMU',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: palette.accentBrass,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$totalUnlocked dari $totalAchievements Lencana Terbuka',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Grid Badges
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: allAchievements.length,
                      itemBuilder: (context, index) {
                        final achievement =
                            allAchievements.values.elementAt(index);
                        final isUnlocked =
                            unlockedSet.contains(achievement.id);

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isUnlocked
                                ? palette.bgSurface
                                : palette.borderSubtle.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isUnlocked
                                  ? palette.accentBrass
                                  : palette.borderSubtle,
                              width: isUnlocked ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isUnlocked
                                      ? palette.accentBrassSoft
                                      : palette.borderSubtle.withValues(alpha: 0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _getIconData(achievement.iconName),
                                  size: 26,
                                  color: isUnlocked
                                      ? palette.accentBrass
                                      : palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                achievement.title,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isUnlocked
                                      ? palette.textPrimary
                                      : palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                achievement.description,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: palette.textSecondary,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
