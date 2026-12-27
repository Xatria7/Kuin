import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/achievements/achievements_screen.dart';
import '../../features/duel/duel_compare_screen.dart';
import '../../features/duel/duel_handover_screen.dart';
import '../../features/duel/duel_setup_screen.dart';
import '../../features/game/game_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/result/result_screen.dart';
import '../../features/review/review_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/play/:seed',
        builder: (_, state) => GameScreen(
          seed: int.tryParse(state.pathParameters['seed'] ?? '') ?? 0,
        ),
      ),
      GoRoute(path: '/result', builder: (_, __) => const ResultScreen()),
      GoRoute(path: '/review', builder: (_, __) => const ReviewScreen()),
      GoRoute(
        path: '/achievements',
        builder: (_, __) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/duel/setup',
        builder: (_, __) => const DuelSetupScreen(),
      ),
      GoRoute(
        path: '/duel/handover',
        builder: (_, __) => const DuelHandoverScreen(),
      ),
      GoRoute(
        path: '/duel/compare',
        builder: (_, __) => const DuelCompareScreen(),
      ),
    ],
  );
});
