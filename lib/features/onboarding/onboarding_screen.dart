import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/repositories_provider.dart';
import '../../shared/widgets/kuin_button.dart';
import '../../shared/widgets/stage_background.dart';

class _SlideData {
  const _SlideData({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

const _slides = [
  _SlideData(
    icon: Icons.school_rounded,
    title: '15 Level Seberapa UIN',
    description:
        'Jawab 15 soal tentang UIN SGD Bandung dengan bobot naik: 4% (mudah), 6% (sedang), dan 10% (sulit) hingga 100%!',
  ),
  _SlideData(
    icon: Icons.timer_rounded,
    title: '30 Detik & Jawaban Final',
    description:
        'Setiap soal punya batas 30 detik. Salah atau waktu habis tidak menghentikan game, tapi nilainya hilang.',
  ),
  _SlideData(
    icon: Icons.support_agent_rounded,
    title: 'Dua Bantuan Andalan',
    description:
        'Gunakan 50:50 untuk menghapus 2 jawaban salah, atau Telepon Dosen/Senior (masing-masing 1× per sesi).',
  ),
  _SlideData(
    icon: Icons.sports_kabaddi_rounded,
    title: 'Main Solo & Tantang Teman',
    description:
        'Kejar julukan "UIN Sejati", kumpulkan lencana, dan adu cepat bersama teman di satu HP dengan soal yang sama!',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(settingsRepositoryProvider)?.setOnboardingDone(true);
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      body: StageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _finish,
                        child: Text(
                          'Lewati',
                          style: TextStyle(color: p.textSecondary),
                        ),
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _slides.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (context, i) {
                          final slide = _slides[i];
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 108,
                                height: 108,
                                decoration: BoxDecoration(
                                  color: i.isEven
                                      ? p.brandPrimarySoft
                                      : p.accentBrassSoft,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: i.isEven
                                        ? p.brandPrimary
                                        : p.accentBrass,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  slide.icon,
                                  size: 52,
                                  color: i.isEven
                                      ? p.brandPrimary
                                      : p.accentBrass,
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style:
                                    AppTextStyles.display(context, size: 24),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body(context),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active ? p.brandPrimary : p.borderSubtle,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    KuinButton(
                      label: isLast ? 'Mulai Main!' : 'Selanjutnya',
                      icon: isLast
                          ? Icons.play_arrow_rounded
                          : Icons.arrow_forward_rounded,
                      onPressed: isLast
                          ? _finish
                          : () {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                              );
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
