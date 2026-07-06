import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/question_entity.dart';
import '../../../domain/entities/quiz_attempt_entity.dart';
import '../../shared/widgets/success_celebration_widget.dart';

/// LessonEvaluationView — hasil akhir kuis modul: skor, lulus/tidak,
/// dan review jawaban salah jika belum lulus.
class LessonEvaluationView extends ConsumerStatefulWidget {
  const LessonEvaluationView({
    super.key,
    required this.attempt,
    required this.questions,
    required this.moduleTitle,
    required this.onContinue,
    required this.onRetake,
  });

  final QuizAttemptEntity attempt;
  final List<QuestionEntity> questions;
  final String moduleTitle;

  /// Dipanggil saat lulus dan pengguna menekan "Lanjutkan".
  final VoidCallback onContinue;

  /// Dipanggil saat tidak lulus dan pengguna menekan "Coba Lagi".
  final VoidCallback onRetake;

  @override
  ConsumerState<LessonEvaluationView> createState() => _LessonEvaluationViewState();
}

class _LessonEvaluationViewState extends ConsumerState<LessonEvaluationView> {
  @override
  void initState() {
    super.initState();
    if (!widget.attempt.passed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(ttsServiceProvider).speak(
              AppStrings.quizResultNarration(widget.attempt.score, widget.attempt.passed),
            );
      });
    }
    // Jika lulus, SuccessCelebrationWidget yang menarasikan (lihat build()).
  }

  @override
  Widget build(BuildContext context) {
    if (widget.attempt.passed) {
      return SuccessCelebrationWidget(
        title: 'Modul ${widget.moduleTitle} Selesai!',
        message: 'Skor kuis Anda: ${widget.attempt.score} persen. Kerja bagus!',
        narration: AppStrings.quizResultNarration(widget.attempt.score, widget.attempt.passed),
        onContinue: widget.onContinue,
      );
    }

    final wrongIndices = <int>[];
    for (var i = 0; i < widget.questions.length; i++) {
      final selected = i < widget.attempt.answers.length ? widget.attempt.answers[i] : null;
      if (selected == null || selected != widget.questions[i].correctOptionIndex) {
        wrongIndices.add(i);
      }
    }

    return Padding(
      padding: const EdgeInsets.all(AppDimens.screenPadH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label:
                'Skor Anda ${widget.attempt.score} persen. Belum lulus. Ambang batas tujuh puluh persen.',
            child: Container(
              padding: const EdgeInsets.all(AppDimens.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.5), width: 2),
              ),
              child: Column(
                children: [
                  const Icon(Icons.replay_rounded, size: AppDimens.iconXl, color: AppColors.error),
                  const SizedBox(height: AppDimens.spaceSm),
                  Text('Skor Anda: ${widget.attempt.score}%',
                      style: AppTextStyles.headlineLarge.copyWith(color: AppColors.error)),
                  const SizedBox(height: AppDimens.spaceXs),
                  Text('Belum lulus. Ambang batas kelulusan: 70%.',
                      style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimens.spaceLg),
          Text('Tinjau Jawaban', style: AppTextStyles.headlineSmall),
          const SizedBox(height: AppDimens.spaceSm),
          Expanded(
            child: ListView.separated(
              itemCount: wrongIndices.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppDimens.spaceSm),
              itemBuilder: (context, idx) {
                final qIndex = wrongIndices[idx];
                final question = widget.questions[qIndex];
                final selected = qIndex < widget.attempt.answers.length
                    ? widget.attempt.answers[qIndex]
                    : null;
                final yourAnswer =
                    selected != null ? question.options[selected] : 'Tidak dijawab';
                final correctAnswer = question.options[question.correctOptionIndex];

                return Semantics(
                  label: AppStrings.quizReviewNarration(
                    question.promptText,
                    yourAnswer,
                    correctAnswer,
                    question.explanationText,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppDimens.spaceMd),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(question.promptText, style: AppTextStyles.titleMedium),
                        const SizedBox(height: AppDimens.spaceXs),
                        Text('Jawaban Anda: $yourAnswer',
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
                        Text('Jawaban benar: $correctAnswer',
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.success)),
                        const SizedBox(height: AppDimens.spaceXs),
                        Text(question.explanationText, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppDimens.spaceMd),
          SizedBox(
            height: AppDimens.touchTarget,
            child: ElevatedButton.icon(
              onPressed: widget.onRetake,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ),
        ],
      ),
    );
  }
}
