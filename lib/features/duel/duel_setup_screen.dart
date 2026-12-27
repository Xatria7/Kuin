import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../profile/profile_provider.dart';
import 'duel_controller.dart';

class DuelSetupScreen extends ConsumerStatefulWidget {
  const DuelSetupScreen({super.key});

  @override
  ConsumerState<DuelSetupScreen> createState() => _DuelSetupScreenState();
}

class _DuelSetupScreenState extends ConsumerState<DuelSetupScreen> {
  late TextEditingController _p1Controller;
  late TextEditingController _p2Controller;

  @override
  void initState() {
    super.initState();
    final activeProfile = ref.read(activeProfileProvider);
    _p1Controller =
        TextEditingController(text: activeProfile?.name ?? 'Pemain 1');
    _p2Controller = TextEditingController(text: 'Teman Kampus');
  }

  @override
  void dispose() {
    _p1Controller.dispose();
    _p2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Setup Tantang Teman'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Info Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.brandPrimarySoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.brandPrimary, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.sports_kabaddi,
                          size: 38, color: palette.brandPrimary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MODE 2 PEMAIN (1 HP)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: palette.brandPrimary,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Pemain 1 & 2 akan mengerjakan 15 soal yang identik secara bergantian.',
                              style: TextStyle(
                                fontSize: 13,
                                color: palette.textPrimary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Player Inputs Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.bgSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, color: palette.brandPrimary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Nama Pemain 1',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _p1Controller,
                        maxLength: 20,
                        decoration: InputDecoration(
                          hintText: 'Masukkan nama Pemain 1',
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: palette.borderSubtle),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.person_outline,
                              color: palette.accentBrass, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Nama Pemain 2',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _p2Controller,
                        maxLength: 20,
                        decoration: InputDecoration(
                          hintText: 'Masukkan nama Pemain 2',
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: palette.borderSubtle),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Start Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.brandPrimary,
                      foregroundColor: palette.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      final ctrl = ref.read(duelControllerProvider.notifier);
                      ctrl.setupDuel(_p1Controller.text, _p2Controller.text);
                      ctrl.startPlayer1();
                      final duelState = ref.read(duelControllerProvider)!;
                      context.push('/play/${duelState.seed}');
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 24),
                    label: const Text(
                      'Mulai Duel (Pemain 1 Pertama)',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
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
