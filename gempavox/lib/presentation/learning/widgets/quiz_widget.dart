import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/stt_service.dart';
import '../../../core/audio/tts_service.dart';
import '../../../core/audio/voice_command_parser.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/failures.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/module_progress_entity.dart';
import '../../../domain/entities/question_entity.dart';
import '../../shared/widgets/error_state_widget.dart';
import '../../shared/widgets/voice_command_listener.dart';
import '../quiz_provider.dart';

/// QuizWidget — mesin kuis akhir modul (multiple choice + true/false).
///
/// Dipasang sebagai konten `GempavoxScaffold.child` di dalam
/// `ModuleContentScreen` saat `currentStep == LessonStep.quiz`.
/// Memanggil [onQuizFinished] setelah kuis berhasil dinilai & disimpan,
/// agar screen induk bisa berpindah ke tahap evaluasi.
class QuizWidget extends ConsumerStatefulWidget {
  const QuizWidget({
    super.key,
    required this.moduleId,
    required this.onQuizFinished,
  });

  final ModuleId moduleId;
  final VoidCallback onQuizFinished;

  @override
  ConsumerState<QuizWidget> createState() => _QuizWidgetState();
}

class _QuizWidgetState extends ConsumerState<QuizWidget> {
  bool _isListening = false;
  String _recognizedText = '';
  int _lastNarratedIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(quizNotifierProvider.notifier).startQuiz(widget.moduleId);
      }
    });
  }

  @override
  void dispose() {
    ref.read(sttServiceProvider).stopListening();
    super.dispose();
  }

  Future<void> _narrateQuestion(QuizInProgress state) async {
    if (_lastNarratedIndex == state.currentIndex) return;
    _lastNarratedIndex = state.currentIndex;

    final tts = ref.read(ttsServiceProvider);
    await tts.stop();
    final q = state.currentQuestion;
    await tts.speak(
      AppStrings.quizQuestionNarration(
        state.currentIndex + 1,
        state.questions.length,
        q.illustrationDescription,
        q.promptText,
        q.options,
      ),
    );
  }

  Future<void> _startVoiceListening(QuizInProgress state) async {
    final tts = ref.read(ttsServiceProvider);
    final stt = ref.read(sttServiceProvider);
    await tts.stop();

    setState(() {
      _isListening = true;
      _recognizedText = '';
    });

    await stt.startListening(
      onResult: (text) => setState(() => _recognizedText = text),
      onFinal: (text) => _handleAnswerVoice(text, state),
      listenFor: const Duration(seconds: 6),
    );
  }

  void _handleAnswerVoice(String text, QuizInProgress state) {
    _cleanupStt();

    final normalized = text.toLowerCase();
    final options = state.currentQuestion.options;

    // 1. Cek jawaban spesifik kuis lebih dulu (huruf, angka kata, atau teks opsi).
    for (var i = 0; i < options.length; i++) {
      final letter = String.fromCharCode('a'.codeUnitAt(0) + i);
      if (normalized.contains(letter) ||
          normalized.contains(options[i].toLowerCase())) {
        ref.read(quizNotifierProvider.notifier).selectAnswer(i);
        return;
      }
    }
    if (state.currentQuestion.type == QuestionType.trueFalse) {
      if (normalized.contains('benar')) {
        ref.read(quizNotifierProvider.notifier).selectAnswer(0);
        return;
      }
      if (normalized.contains('salah')) {
        ref.read(quizNotifierProvider.notifier).selectAnswer(1);
        return;
      }
    }

    // 2. Fallback ke perintah umum (ulangi/kembali/dll).
    final parsed = VoiceCommandParser.parse(text);
    if (parsed.command == VoiceCommand.repeat) {
      _lastNarratedIndex = -1;
      _narrateQuestion(state);
    } else {
      ref.read(ttsServiceProvider).speak(
          'Jawaban tidak dikenali. Ucapkan huruf pilihan, misalnya A, atau kata benar atau salah.');
    }
  }

  void _cleanupStt() {
    ref.read(sttServiceProvider).stopListening();
    if (mounted) {
      setState(() {
        _isListening = false;
        _recognizedText = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizNotifierProvider);

    ref.listen<QuizState>(quizNotifierProvider, (previous, next) {
      if (next is QuizCompleted) {
        widget.onQuizFinished();
      }
    });

    return switch (quizState) {
      QuizIdle() || QuizSubmitting() => const Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
      QuizInProgress() => _buildInProgress(quizState),
      QuizCompleted() => const Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
      QuizError(:final failure) => Padding(
          padding: const EdgeInsets.all(AppDimens.screenPadH),
          child: ErrorStateWidget(
            title: 'Gagal Memproses Kuis',
            message: failure.userNarration,
            suggestion: 'Coba mulai ulang kuis.',
            narration: failure.userNarration,
            onRetry: () =>
                ref.read(quizNotifierProvider.notifier).startQuiz(widget.moduleId),
          ),
        ),
    };
  }

  Widget _buildInProgress(QuizInProgress state) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _narrateQuestion(state));
    final q = state.currentQuestion;
    final selected = state.selectedAnswers[state.currentIndex];

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppDimens.screenPadH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pertanyaan ${state.currentIndex + 1} dari ${state.questions.length}',
                    style: AppTextStyles.bodySmall,
                  ),
                  const Icon(Icons.quiz_rounded, color: AppColors.secondary),
                ],
              ),
              const SizedBox(height: AppDimens.spaceSm),
              LinearProgressIndicator(
                value: (state.currentIndex + 1) / state.questions.length,
                backgroundColor: AppColors.surface,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              ),
              const SizedBox(height: AppDimens.spaceLg),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Slot ilustrasi — teks kaya untuk Semantics, pengganti aset gambar.
                      Semantics(
                        label: q.illustrationDescription,
                        child: ExcludeSemantics(
                          child: Container(
                            padding: const EdgeInsets.all(AppDimens.spaceMd),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.image_rounded,
                                    color: AppColors.textSecondary, size: AppDimens.iconLg),
                                const SizedBox(width: AppDimens.spaceSm),
                                Expanded(
                                  child: Text(
                                    q.illustrationDescription,
                                    style: AppTextStyles.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimens.spaceMd),
                      Text(
                        q.promptText,
                        style: AppTextStyles.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimens.spaceLg),
                      ...List.generate(q.options.length, (i) {
                        final isSelected = selected == i;
                        final letter = String.fromCharCode('A'.codeUnitAt(0) + i);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppDimens.spaceSm),
                          child: Semantics(
                            button: true,
                            selected: isSelected,
                            label: '$letter: ${q.options[i]}${isSelected ? ", dipilih" : ""}',
                            child: SizedBox(
                              height: AppDimens.touchTarget,
                              width: double.infinity,
                              child: isSelected
                                  ? ElevatedButton(
                                      onPressed: () {
                                        HapticFeedback.selectionClick();
                                        ref
                                            .read(quizNotifierProvider.notifier)
                                            .selectAnswer(i);
                                      },
                                      child: Text('$letter: ${q.options[i]}',
                                          textAlign: TextAlign.center),
                                    )
                                  : OutlinedButton(
                                      onPressed: () {
                                        HapticFeedback.selectionClick();
                                        ref
                                            .read(quizNotifierProvider.notifier)
                                            .selectAnswer(i);
                                      },
                                      child: Text('$letter: ${q.options[i]}',
                                          textAlign: TextAlign.center),
                                    ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.spaceMd),
              Row(
                children: [
                  if (state.currentIndex > 0)
                    Expanded(
                      child: SizedBox(
                        height: AppDimens.touchTarget,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              ref.read(quizNotifierProvider.notifier).previousQuestion(),
                          icon: const Icon(Icons.skip_previous_rounded),
                          label: const Text('Kembali'),
                        ),
                      ),
                    ),
                  if (state.currentIndex > 0) const SizedBox(width: AppDimens.spaceSm),
                  Expanded(
                    child: SizedBox(
                      height: AppDimens.touchTarget,
                      child: ElevatedButton.icon(
                        onPressed: state.hasAnsweredCurrent
                            ? () {
                                if (state.isLastQuestion) {
                                  ref.read(quizNotifierProvider.notifier).submitQuiz();
                                } else {
                                  ref.read(quizNotifierProvider.notifier).nextQuestion();
                                }
                              }
                            : null,
                        icon: Icon(state.isLastQuestion
                            ? Icons.check_circle_rounded
                            : Icons.skip_next_rounded),
                        label: Text(state.isLastQuestion ? 'Selesai' : 'Lanjut'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spaceSm),
              SizedBox(
                height: AppDimens.touchTarget,
                child: ElevatedButton.icon(
                  onPressed: () => _startVoiceListening(state),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.tertiary),
                  icon: const Icon(Icons.mic_rounded),
                  label: const Text('Jawab dengan Suara'),
                ),
              ),
            ],
          ),
        ),
        VoiceCommandListener(
          isListening: _isListening,
          recognizedText: _recognizedText,
          onCancel: _cleanupStt,
        ),
      ],
    );
  }
}
