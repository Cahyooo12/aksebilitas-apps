import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/module_progress_entity.dart';
import '../../domain/entities/question_entity.dart';
import '../../domain/entities/quiz_attempt_entity.dart';
import 'content/lesson_content_registry.dart';

/// State kuis — sealed class untuk seluruh lifecycle pengerjaan kuis modul.
sealed class QuizState {
  const QuizState();
}

final class QuizIdle extends QuizState {
  const QuizIdle();
}

final class QuizInProgress extends QuizState {
  const QuizInProgress({
    required this.moduleId,
    required this.questions,
    required this.currentIndex,
    required this.selectedAnswers,
    required this.isListeningForVoice,
    required this.startedAt,
  });

  final ModuleId moduleId;
  final List<QuestionEntity> questions;
  final int currentIndex;
  final List<int?> selectedAnswers;
  final bool isListeningForVoice;
  final DateTime startedAt;

  QuestionEntity get currentQuestion => questions[currentIndex];
  bool get isLastQuestion => currentIndex == questions.length - 1;
  bool get hasAnsweredCurrent => selectedAnswers[currentIndex] != null;

  QuizInProgress copyWith({
    int? currentIndex,
    List<int?>? selectedAnswers,
    bool? isListeningForVoice,
  }) {
    return QuizInProgress(
      moduleId: moduleId,
      questions: questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
      isListeningForVoice: isListeningForVoice ?? this.isListeningForVoice,
      startedAt: startedAt,
    );
  }
}

final class QuizSubmitting extends QuizState {
  const QuizSubmitting();
}

final class QuizCompleted extends QuizState {
  const QuizCompleted({required this.attempt, required this.questions});

  final QuizAttemptEntity attempt;
  final List<QuestionEntity> questions;
}

final class QuizError extends QuizState {
  const QuizError({required this.failure});
  final Failure failure;
}

/// StateNotifier untuk mengelola lifecycle pengerjaan kuis modul.
/// Mirip pola [SimulationNotifier] di `simulation_provider.dart`.
class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier(this._ref) : super(const QuizIdle());

  final Ref _ref;

  /// Mulai (atau ulangi) kuis untuk [moduleId].
  void startQuiz(ModuleId moduleId) {
    final content = lessonContentRegistry[moduleId];
    final questions = content?.quizQuestions ?? const [];
    state = QuizInProgress(
      moduleId: moduleId,
      questions: questions,
      currentIndex: 0,
      selectedAnswers: List<int?>.filled(questions.length, null),
      isListeningForVoice: false,
      startedAt: DateTime.now(),
    );
  }

  /// Pilih jawaban untuk pertanyaan yang sedang ditampilkan.
  void selectAnswer(int optionIndex) {
    final current = state;
    if (current is! QuizInProgress) return;

    final updatedAnswers = [...current.selectedAnswers];
    updatedAnswers[current.currentIndex] = optionIndex;

    state = current.copyWith(selectedAnswers: updatedAnswers);
  }

  /// Maju ke pertanyaan berikutnya (tidak berlaku pada pertanyaan terakhir).
  void nextQuestion() {
    final current = state;
    if (current is! QuizInProgress || current.isLastQuestion) return;
    state = current.copyWith(currentIndex: current.currentIndex + 1);
  }

  /// Kembali ke pertanyaan sebelumnya.
  void previousQuestion() {
    final current = state;
    if (current is! QuizInProgress || current.currentIndex == 0) return;
    state = current.copyWith(currentIndex: current.currentIndex - 1);
  }

  void setListeningForVoice(bool isListening) {
    final current = state;
    if (current is! QuizInProgress) return;
    state = current.copyWith(isListeningForVoice: isListening);
  }

  /// Nilai dan simpan hasil kuis.
  Future<void> submitQuiz() async {
    final current = state;
    if (current is! QuizInProgress) return;

    state = const QuizSubmitting();

    final useCase = _ref.read(submitQuizAttemptUseCaseProvider);
    final userId = _ref.read(currentUserIdProvider);

    final result = await useCase.call(
      userId: userId,
      moduleId: current.moduleId,
      questions: current.questions,
      answers: current.selectedAnswers,
      startedAt: current.startedAt,
    );

    state = result.fold(
      onSuccess: (attempt) =>
          QuizCompleted(attempt: attempt, questions: current.questions),
      onFailure: (failure) => QuizError(failure: failure as Failure),
    );
  }

  /// Reset ke idle (dipanggil saat keluar dari layar kuis).
  void reset() {
    state = const QuizIdle();
  }
}

/// Provider untuk QuizNotifier — dibuat baru tiap masuk tahap kuis suatu modul.
final quizNotifierProvider =
    StateNotifierProvider.autoDispose<QuizNotifier, QuizState>(
  (ref) => QuizNotifier(ref),
);
