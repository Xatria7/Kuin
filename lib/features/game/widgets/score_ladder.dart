import 'package:material_ui/material_ui.dart';

import '../../../core/constants/game_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/game_session.dart';
import '../../../data/models/question.dart';

/// Strip 15 titik. Diketuk → tangga penuh.
class ScoreLadder extends StatelessWidget {
  const ScoreLadder({
    super.key,
    required this.answers,
    required this.currentLevel,
  });

  final List<AnswerRecord> answers;
  final int currentLevel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      label: 'Tangga skor, level $currentLevel dari ${GameConfig.totalLevels}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) =>
              _FullLadder(answers: answers, currentLevel: currentLevel),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var level = 1; level <= GameConfig.totalLevels; level++)
                Container(
                  width: level == currentLevel ? 14 : 10,
                  height: level == currentLevel ? 14 : 10,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: _dot(p, level),
                ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _dot(KuinPalette p, int level) {
    final record = level <= answers.length ? answers[level - 1] : null;
    if (record != null) {
      return BoxDecoration(
        shape: BoxShape.circle,
        color: record.outcome == AnswerOutcome.correct
            ? p.accentBrass
            : p.borderSubtle,
      );
    }
    if (level == currentLevel) {
      return BoxDecoration(
        shape: BoxShape.circle,
        color: p.brandPrimary,
        border: Border.all(color: p.accentBrass, width: 2),
      );
    }
    return BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: p.borderSubtle, width: 1.5),
    );
  }
}

class _FullLadder extends StatelessWidget {
  const _FullLadder({required this.answers, required this.currentLevel});

  final List<AnswerRecord> answers;
  final int currentLevel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var level = GameConfig.totalLevels; level >= 1; level--)
              _row(p, level),
          ],
        ),
      ),
    );
  }

  Widget _row(KuinPalette p, int level) {
    final record = level <= answers.length ? answers[level - 1] : null;
    final active = level == currentLevel && record == null;
    final points = GameConfig.levelPoints[level - 1];
    final cumulative =
        GameConfig.levelPoints.take(level).fold(0, (a, b) => a + b);
    final (String mark, Color color) = record == null
        ? (active ? '▶' : '', p.brandPrimary)
        : record.outcome == AnswerOutcome.correct
            ? ('✓', p.accentBrass)
            : ('✗', p.textSecondary);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: active ? p.brandPrimarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$level',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: p.textSecondary,
              ),
            ),
          ),
          SizedBox(
            width: 24,
            child: Text(mark, style: TextStyle(color: color, fontSize: 16)),
          ),
          Expanded(
            child: Text(
              '+$points%',
              style: TextStyle(
                color: p.textPrimary,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            '$cumulative%',
            style: TextStyle(
              color: p.accentBrass,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
