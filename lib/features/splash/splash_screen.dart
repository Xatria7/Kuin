import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../shared/widgets/stage_background.dart';
import '../profile/profile_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    await ref.read(activeProfileProvider.notifier).refresh();
    final activeProfile = ref.read(activeProfileProvider);
    final profiles = await ref.read(profileRepositoryProvider).getAllProfiles();
    final settings = ref.read(settingsRepositoryProvider)?.loadSettings();
    final onboardingDone = settings?.onboardingDone ?? false;

    if (!mounted) return;

    if (activeProfile == null && profiles.isEmpty) {
      context.go('/profile/setup');
    } else if (!onboardingDone) {
      context.go('/onboarding');
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      body: StageBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/images/kuin-logo.png',
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: p.brandPrimarySoft,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: p.accentBrass, width: 2),
                    ),
                    child: Icon(
                      Icons.school_rounded,
                      size: 52,
                      color: p.brandPrimary,
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms).scaleXY(begin: 0.85, end: 1),
              const SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  style: AppTextStyles.display(context, size: 48),
                  children: [
                    const TextSpan(text: Strings.appName),
                    TextSpan(text: '.', style: TextStyle(color: p.accentBrass)),
                  ],
                ),
              ).animate(delay: 150.ms).fadeIn(),
              const SizedBox(height: 6),
              Text(Strings.appTagline, style: AppTextStyles.body(context))
                  .animate(delay: 250.ms)
                  .fadeIn(),
            ],
          ),
        ),
      ),
    );
  }
}
