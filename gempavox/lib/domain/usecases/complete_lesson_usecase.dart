import '../../core/utils/result.dart';
import '../entities/module_progress_entity.dart';
import '../repositories/module_progress_repository.dart';
import 'unlock_next_module_usecase.dart';

/// Use Case untuk menandai modul selesai (kuis lulus) dan membuka modul
/// berikutnya. Ini implementasi nyata dari perilaku yang sebelumnya hanya
/// `// TODO V2` di `ModuleContentScreen._finishModule()`.
class CompleteLessonUseCase {
  const CompleteLessonUseCase(
    this._moduleProgressRepository,
    this._unlockNextModuleUseCase,
  );

  final ModuleProgressRepository _moduleProgressRepository;
  final UnlockNextModuleUseCase _unlockNextModuleUseCase;

  Future<Result<void>> call({
    required String userId,
    required ModuleId moduleId,
  }) async {
    final progressResult =
        await _moduleProgressRepository.getProgress(userId, moduleId);

    return progressResult.flatMapAsync((existing) async {
      final updated = (existing ??
              ModuleProgressEntity(moduleId: moduleId, userId: userId))
          .copyWith(
        status: ModuleStatus.completed,
        completedAt: DateTime.now(),
      );

      final saveResult = await _moduleProgressRepository.saveProgress(updated);

      return saveResult.flatMapAsync<void>((_) async {
        final unlockResult = await _unlockNextModuleUseCase.call(
          userId: userId,
          completedModuleId: moduleId,
        );
        if (unlockResult.isFailure) {
          return Result.failure(unlockResult.failureOrNull!);
        }
        return Result.success(null);
      });
    });
  }
}
