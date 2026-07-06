import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/lesson_step.dart';
import '../../domain/entities/module_progress_entity.dart';
import '../../domain/entities/quiz_attempt_entity.dart';
import '../shared/widgets/gempavox_scaffold.dart';
import 'content/lesson_content_registry.dart';
import 'learning_provider.dart';
import 'quiz_provider.dart';
import 'widgets/explanation_step_view.dart';
import 'widgets/lesson_evaluation_view.dart';
import 'widgets/mini_challenge_widget.dart';
import 'widgets/quiz_widget.dart';

/// ModuleContentScreen — step-router satu modul lesson.
///
/// Merender salah satu dari empat tahap ([LessonStep]) berdasarkan
/// `ModuleProgressEntity.currentStep` yang tersimpan: penjelasan →
/// mini-challenge → kuis → evaluasi. Tidak menggunakan sub-route terpisah
/// (lihat catatan arsitektur di plan Stage 1) karena tahap-tahap ini adalah
/// sub-state berurutan dari satu sesi belajar, bukan entry point independen.
class ModuleContentScreen extends ConsumerStatefulWidget {
  const ModuleContentScreen({super.key, required this.moduleIdName});

  final String moduleIdName;

  @override
  ConsumerState<ModuleContentScreen> createState() => _ModuleContentScreenState();
}

class _ModuleContentScreenState extends ConsumerState<ModuleContentScreen> {
  bool _isLoading = true;
  LessonStep _currentStep = LessonStep.explanation;
  int _initialSectionIndex = 0;
  String? _lastQuizAttemptId;
  QuizAttemptEntity? _fallbackAttempt;

  ModuleId get _moduleId {
    return ModuleId.values.firstWhere(
      (e) => e.name == widget.moduleIdName,
      orElse: () => ModuleId.whatIsEarthquake,
    );
  }

  String get _moduleTitle {
    return switch (_moduleId) {
      ModuleId.whatIsEarthquake => 'Apa itu Gempa?',
      ModuleId.beforeEarthquake => 'Sebelum Gempa',
      ModuleId.duringEarthquake => 'Saat Gempa',
      ModuleId.afterEarthquake => 'Setelah Gempa',
    };
  }

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final userId = ref.read(currentUserIdProvider);
    final repo = ref.read(moduleProgressRepositoryProvider);
    final result = await repo.getProgress(userId, _moduleId);
    final progress = result.fold(onSuccess: (p) => p, onFailure: (_) => null);

    if (!mounted) return;
    setState(() {
      _currentStep = progress?.currentStep ?? LessonStep.explanation;
      _initialSectionIndex = progress?.completedSections.length ?? 0;
      _lastQuizAttemptId = progress?.lastQuizAttemptId;
      _isLoading = false;
    });

    if (_currentStep == LessonStep.evaluation && _lastQuizAttemptId != null) {
      await _loadFallbackAttempt(_lastQuizAttemptId!);
    }
  }

  Future<void> _loadFallbackAttempt(String attemptId) async {
    final attemptRepo = ref.read(quizAttemptRepositoryProvider);
    final result = await attemptRepo.getAttempt(attemptId);
    if (!mounted) return;
    setState(() {
      _fallbackAttempt = result.fold(onSuccess: (a) => a, onFailure: (_) => null);
    });
  }

  Future<void> _advanceStep(LessonStep newStep) async {
    final userId = ref.read(currentUserIdProvider);
    final useCase = ref.read(advanceLessonStepUseCaseProvider);
    await useCase.call(userId: userId, moduleId: _moduleId, newStep: newStep);
    if (!mounted) return;
    setState(() => _currentStep = newStep);
  }

  void _goToEvaluation() {
    if (!mounted) return;
    setState(() => _currentStep = LessonStep.evaluation);
  }

  Future<void> _handleLessonPassed() async {
    HapticFeedback.heavyImpact();
    final userId = ref.read(currentUserIdProvider);
    final useCase = ref.read(completeLessonUseCaseProvider);
    await useCase.call(userId: userId, moduleId: _moduleId);
    ref.invalidate(learningProgressProvider);
    if (mounted) context.pop();
  }

  Future<void> _handleRetake() async {
    setState(() => _fallbackAttempt = null);
    await _advanceStep(LessonStep.quiz);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return GempavoxScaffold(
        title: _moduleTitle,
        screenNarration: '',
        child: const Center(child: CircularProgressIndicator(color: AppColors.secondary)),
      );
    }

    return GempavoxScaffold(
      title: _moduleTitle,
      screenNarration: '', // narasi ditangani manual per tahap
      child: _buildStep(),
    );
  }

  Widget _buildStep() {
    final content = lessonContentRegistry[_moduleId]!;

    switch (_currentStep) {
      case LessonStep.explanation:
        return ExplanationStepView(
          moduleId: _moduleId,
          moduleTitle: _moduleTitle,
          sections: content.sections,
          initialSectionIndex: _initialSectionIndex,
          onAllSectionsCompleted: () => _advanceStep(LessonStep.miniChallenge),
        );
      case LessonStep.miniChallenge:
        return MiniChallengeWidget(
          question: content.miniChallenge,
          onContinue: () => _advanceStep(LessonStep.quiz),
        );
      case LessonStep.quiz:
        return QuizWidget(
          moduleId: _moduleId,
          onQuizFinished: _goToEvaluation,
        );
      case LessonStep.evaluation:
        return _buildEvaluation();
    }
  }

  Widget _buildEvaluation() {
    final quizState = ref.watch(quizNotifierProvider);

    if (quizState is QuizCompleted) {
      return LessonEvaluationView(
        attempt: quizState.attempt,
        questions: quizState.questions,
        moduleTitle: _moduleTitle,
        onContinue: _handleLessonPassed,
        onRetake: _handleRetake,
      );
    }

    if (_fallbackAttempt != null) {
      return LessonEvaluationView(
        attempt: _fallbackAttempt!,
        questions: lessonContentRegistry[_moduleId]!.quizQuestions,
        moduleTitle: _moduleTitle,
        onContinue: _handleLessonPassed,
        onRetake: _handleRetake,
      );
    }

    // Data percobaan kuis hilang/korup — arahkan ulang ke kuis daripada
    // menampilkan layar kosong.
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleRetake());
    return const Center(child: CircularProgressIndicator(color: AppColors.secondary));
  }
}
