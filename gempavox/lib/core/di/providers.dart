import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/module_progress_repository_impl.dart';
import '../../data/repositories/quiz_attempt_repository_impl.dart';
import '../../data/repositories/simulation_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/module_progress_repository.dart';
import '../../domain/repositories/quiz_attempt_repository.dart';
import '../../domain/repositories/simulation_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/usecases/advance_lesson_step_usecase.dart';
import '../../domain/usecases/complete_lesson_usecase.dart';
import '../../domain/usecases/get_all_module_progress_usecase.dart';
import '../../domain/usecases/submit_quiz_attempt_usecase.dart';
import '../../domain/usecases/update_module_progress_usecase.dart';
import '../../domain/usecases/unlock_next_module_usecase.dart';
import '../../domain/usecases/start_simulation_usecase.dart';
import '../../domain/usecases/complete_simulation_usecase.dart';

/// Dependency Injection — semua provider global GEMPAVOX.
///
/// Urutan:
///   1. Audio Services (TTS, STT)
///   2. Repositories (local data)
///   3. Use Cases (business logic)
///   4. Feature-level providers ada di masing-masing feature/presentation/

// ─────────────────────────────────────────────────────────────
// AUDIO SERVICES (sudah ada di masing-masing file, re-export)
// ─────────────────────────────────────────────────────────────
// ttsServiceProvider → lib/core/audio/tts_service.dart
// sttServiceProvider → lib/core/audio/stt_service.dart

// ─────────────────────────────────────────────────────────────
// REPOSITORIES
// ─────────────────────────────────────────────────────────────

final moduleProgressRepositoryProvider =
    Provider<ModuleProgressRepository>((ref) {
  return ModuleProgressRepositoryImpl();
});

final simulationRepositoryProvider =
    Provider<SimulationRepository>((ref) {
  return SimulationRepositoryImpl();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl();
});

final quizAttemptRepositoryProvider = Provider<QuizAttemptRepository>((ref) {
  return QuizAttemptRepositoryImpl();
});

// ─────────────────────────────────────────────────────────────
// USE CASES
// ─────────────────────────────────────────────────────────────

final getAllModuleProgressUseCaseProvider =
    Provider<GetAllModuleProgressUseCase>((ref) {
  return GetAllModuleProgressUseCase(
      ref.watch(moduleProgressRepositoryProvider));
});

final updateModuleProgressUseCaseProvider =
    Provider<UpdateModuleProgressUseCase>((ref) {
  return UpdateModuleProgressUseCase(
      ref.watch(moduleProgressRepositoryProvider));
});

final unlockNextModuleUseCaseProvider =
    Provider<UnlockNextModuleUseCase>((ref) {
  return UnlockNextModuleUseCase(
      ref.watch(moduleProgressRepositoryProvider));
});

final startSimulationUseCaseProvider =
    Provider<StartSimulationUseCase>((ref) {
  return StartSimulationUseCase(
      ref.watch(simulationRepositoryProvider));
});

final completeSimulationUseCaseProvider =
    Provider<CompleteSimulationUseCase>((ref) {
  return CompleteSimulationUseCase(
      ref.watch(simulationRepositoryProvider));
});

final submitQuizAttemptUseCaseProvider =
    Provider<SubmitQuizAttemptUseCase>((ref) {
  return SubmitQuizAttemptUseCase(
    ref.watch(quizAttemptRepositoryProvider),
    ref.watch(moduleProgressRepositoryProvider),
  );
});

final advanceLessonStepUseCaseProvider =
    Provider<AdvanceLessonStepUseCase>((ref) {
  return AdvanceLessonStepUseCase(ref.watch(moduleProgressRepositoryProvider));
});

final completeLessonUseCaseProvider = Provider<CompleteLessonUseCase>((ref) {
  return CompleteLessonUseCase(
    ref.watch(moduleProgressRepositoryProvider),
    ref.watch(unlockNextModuleUseCaseProvider),
  );
});

// ─────────────────────────────────────────────────────────────
// CURRENT USER ID
// ─────────────────────────────────────────────────────────────

/// ID pengguna saat ini. Di MVP: selalu user lokal tunggal.
/// Di V2: baca dari auth provider.
final currentUserIdProvider = Provider<String>((ref) {
  return 'local_user';
});
