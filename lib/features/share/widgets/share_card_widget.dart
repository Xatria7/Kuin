import 'package:material_ui/material_ui.dart';

import '../../../core/constants/game_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/game_session.dart';
import '../../../data/models/question.dart';
import '../../../domain/scoring.dart';

class ShareCardWidget extends StatelessWidget {
  final GlobalKey repaintKey;
  final GameSessionResult session;
  final String playerName;

  const ShareCardWidget({
    super.key,
    required this.repaintKey,
    required this.session,
    required this.playerName,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final titleInfo = titleFor(session.scorePercent);

    return RepaintBoundary(
      key: repaintKey,
      child: Container(
        width: 360,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: palette.bgGround,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.accentBrass, width: 2.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Logo & App Title
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/kuin-logo.png',
                    height: 36,
                    width: 36,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Kuin.',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: palette.brandPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Kuis Seberapa UIN Kamu',
              style: TextStyle(
                fontSize: 12,
                color: palette.textSecondary,
              ),
            ),

            const SizedBox(height: 18),

            // Giant Percentage
            Text(
              '${session.scorePercent}%',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 64,
                fontWeight: FontWeight.w800,
                height: 1.0,
                color: palette.accentBrass,
              ),
            ),
            const SizedBox(height: 8),

            // Julukan Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: palette.accentBrassSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.accentBrass),
              ),
              child: Text(
                titleInfo.title,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: palette.accentBrass,
                ),
              ),
            ),

            const SizedBox(height: 10),
            Text(
              'Mahasiswa: $playerName',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),

            const SizedBox(height: 18),

            // 15 Level Indicators Grid
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: List.generate(GameConfig.totalLevels, (idx) {
                final isCorrect = idx < session.answers.length &&
                    session.answers[idx].outcome == AnswerOutcome.correct;

                return Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isCorrect ? palette.correctBg : palette.wrongBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCorrect ? palette.correct : palette.wrong,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '${idx + 1}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isCorrect ? palette.correct : palette.wrong,
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 20),
            Divider(color: palette.borderSubtle, thickness: 1),
            const SizedBox(height: 8),

            Text(
              '#SeberapaUINKamu · UIN Sunan Gunung Djati Bandung',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: palette.brandPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
