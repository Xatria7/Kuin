import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../models/quiz_models.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'stage_result_screen.dart';

class QuizScreen extends StatelessWidget {
  final GameProvider provider;

  const QuizScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final stage = provider.currentStage;
        final question = provider.currentQuestion;
        final totalQuestions = stage.questions.length;
        final qIndex = provider.currentQuestionIndex + 1;

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final primaryColor = isDark
            ? KuinColors.darkBrandPrimary
            : KuinColors.lightBrandPrimary;
        final primarySoft = isDark
            ? KuinColors.darkBrandPrimarySoft
            : KuinColors.lightBrandPrimarySoft;
        final bgSurface = isDark
            ? KuinColors.darkBgSurface
            : KuinColors.lightBgSurface;
        final bgSurfaceAlt = isDark
            ? KuinColors.darkBgSurfaceAlt
            : KuinColors.lightBgSurfaceAlt;
        final borderSubtle = isDark
            ? KuinColors.darkBorderSubtle
            : KuinColors.lightBorderSubtle;
        final textSecondary = isDark
            ? KuinColors.darkTextSecondary
            : KuinColors.lightTextSecondary;
        final brassColor = isDark
            ? KuinColors.darkAccentBrass
            : KuinColors.lightAccentBrass;

        final stateCorrect = isDark
            ? KuinColors.darkStateCorrect
            : KuinColors.lightStateCorrect;
        final stateCorrectBg = isDark
            ? KuinColors.darkStateCorrectBg
            : KuinColors.lightStateCorrectBg;
        final stateWrong = isDark
            ? KuinColors.darkStateWrong
            : KuinColors.lightStateWrong;
        final stateWrongBg = isDark
            ? KuinColors.darkStateWrongBg
            : KuinColors.lightStateWrongBg;

        final isUrgent = provider.timeLeft <= 4;
        final timerPct = provider.timeLeft / stage.timePerQuestion;
        final progressPct = qIndex / totalQuestions;

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    children: [
                      // HUD Top
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: primarySoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Stage ${provider.currentStageIndex + 1} · ${stage.name}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ),
                          Text(
                            '$qIndex/$totalQuestions',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textSecondary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isUrgent ? stateWrongBg : bgSurface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isUrgent ? stateWrong : borderSubtle,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: 16,
                                  color: isUrgent ? stateWrong : textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${provider.timeLeft}s',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isUrgent ? stateWrong : textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Progress Track
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progressPct,
                          minHeight: 8,
                          backgroundColor: bgSurfaceAlt,
                          valueColor: AlwaysStoppedAnimation(primaryColor),
                        ),
                      ),

                      const SizedBox(height: 4),

                      // Timer Track
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: timerPct.clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: bgSurfaceAlt,
                          valueColor: AlwaysStoppedAnimation(
                              isUrgent ? stateWrong : brassColor),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Question Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: bgSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderSubtle),
                        ),
                        child: Text(
                          question.q,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Options List
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: question.options.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final optionText = question.options[index];
                            final letters = ['A', 'B', 'C', 'D'];
                            final isCorrectOption = index == question.correct;
                            final isSelected =
                                provider.selectedAnswerIndex == index;

                            Color btnBg = bgSurface;
                            Color btnBorder = borderSubtle;
                            Color letterBg = bgSurfaceAlt;
                            Color letterText =
                                Theme.of(context).colorScheme.onSurface;

                            if (provider.isAnswered) {
                              if (isCorrectOption) {
                                btnBg = stateCorrectBg;
                                btnBorder = stateCorrect;
                                letterBg = stateCorrect;
                                letterText = Colors.white;
                              } else if (isSelected && !isCorrectOption) {
                                btnBg = stateWrongBg;
                                btnBorder = stateWrong;
                                letterBg = stateWrong;
                                letterText = Colors.white;
                              }
                            }

                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: provider.isAnswered
                                    ? null
                                    : () {
                                        provider.submitAnswer(index);
                                      },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: btnBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border:
                                        Border.all(color: btnBorder, width: 1.5),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: letterBg,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          letters[index],
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: letterText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          optionText,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Feedback Box
                      if (provider.isAnswered) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: provider.selectedAnswerIndex ==
                                    question.correct
                                ? stateCorrectBg
                                : stateWrongBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: provider.selectedAnswerIndex ==
                                      question.correct
                                  ? stateCorrect
                                  : stateWrong,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    provider.selectedAnswerIndex ==
                                            question.correct
                                        ? Icons.check_circle
                                        : Icons.cancel,
                                    color: provider.selectedAnswerIndex ==
                                            question.correct
                                        ? stateCorrect
                                        : stateWrong,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    provider.isTimeout
                                        ? 'Waktu habis!'
                                        : (provider.selectedAnswerIndex ==
                                                question.correct
                                            ? 'Tepat sekali!'
                                            : 'Kurang tepat nih.'),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: provider.selectedAnswerIndex ==
                                              question.correct
                                          ? stateCorrect
                                          : stateWrong,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                question.explain,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor:
                                        isDark ? Colors.black : Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () {
                                    final hasNext = provider.nextQuestion();
                                    if (!hasNext) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              StageResultScreen(
                                                  provider: provider),
                                        ),
                                      );
                                    }
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        qIndex >= totalQuestions
                                            ? 'Lihat Hasil Stage'
                                            : 'Soal Berikutnya',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward, size: 18),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
