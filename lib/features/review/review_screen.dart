import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/game_session.dart';
import '../../data/models/question.dart';
import '../../shared/widgets/stage_background.dart';
import '../game/game_controller.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(lastSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.reviewTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/result'),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: StageBackground(
        child: SafeArea(
          child: session == null
              ? Center(
                  child: Text(Strings.noSession,
                      style: AppTextStyles.body(context)),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: session.answers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) =>
                          _ReviewTile(session: session, index: i),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.session, required this.index});

  final GameSessionResult session;
  final int index;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final q = session.questions[index];
    final a = session.answers[index];
    final options = q.options;
    final (String mark, Color color) = switch (a.outcome) {
      AnswerOutcome.correct => ('✓', p.correct),
      AnswerOutcome.wrong => ('✗', p.wrong),
      AnswerOutcome.timeout => ('⏱', p.warning),
    };
    final yours = a.selectedIndex == null
        ? Strings.noAnswer
        : '${'ABCD'[a.selectedIndex!]}. ${options[a.selectedIndex!]}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text(
                  mark,
                  style: TextStyle(
                      color: p.onPrimary, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 10),
              Text('Level ${q.level}', style: AppTextStyles.label(context)),
              const Spacer(),
              Text(
                '+${a.pointsEarned}%',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: p.accentBrass,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(q.source.text, style: AppTextStyles.answer(context)),
          const SizedBox(height: 10),
          _line(context, Strings.yourAnswer, yours, color),
          _line(
            context,
            Strings.rightAnswer,
            '${'ABCD'[q.correctIndex]}. ${options[q.correctIndex]}',
            p.correct,
          ),
          const SizedBox(height: 8),
          Text(
            '${Strings.explanation}: ${q.source.explanation}',
            style: AppTextStyles.body(context),
          ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: AppTextStyles.body(context),
            ),
            TextSpan(
              text: value,
              style: TextStyle(fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
