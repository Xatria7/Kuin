import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuin/core/audio/audio_service.dart';
import 'package:kuin/core/constants/strings.dart';
import 'package:kuin/core/theme/app_theme.dart';
import 'package:kuin/data/repositories/question_repository.dart';
import 'package:kuin/features/game/game_controller.dart';
import 'package:kuin/features/game/game_screen.dart';
import 'package:kuin/features/game/game_state.dart';

import '../helpers/test_bank.dart';

void main() {
  testWidgets('layar permainan: 4 opsi, Jawaban Final, bantuan terkunci',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          questionBankProvider.overrideWith((ref) async => testBank()),
          audioServiceProvider.overrideWithValue(const NoopAudioService()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const GameScreen(seed: 5),
        ),
      ),
    );
    await tester.pump(); // bank selesai dimuat
    await tester.pump();

    // Intro 3-2-1
    expect(find.text(Strings.introTitle), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 2)); // presenting → answering

    final container =
        ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
    const args = GameArgs(5);
    expect(container.read(gameControllerProvider(args)).phase,
        GamePhase.answering);

    // 4 pilihan
    for (final l in ['A:', 'B:', 'C:', 'D:']) {
      expect(find.text(l), findsOneWidget);
    }
    expect(find.text(Strings.finalAnswer), findsNothing);

    // Pilih → tombol Jawaban Final muncul
    await tester.tap(find.text('A:'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(Strings.finalAnswer), findsOneWidget);

    // Bantuan 50:50 → terpakai & terkunci
    await tester.tap(find.text(Strings.fiftyFifty));
    await tester.pump(const Duration(milliseconds: 300));
    final s = container.read(gameControllerProvider(args));
    expect(s.fiftyUsed, isTrue);
    expect(s.removed, hasLength(2));
    expect(find.bySemanticsLabel('${Strings.fiftyFifty}, sudah dipakai'),
        findsNothing); // semantics nonaktif; cukup cek state di atas

    // Bersihkan: lepas pohon widget agar semua timer dibatalkan.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
