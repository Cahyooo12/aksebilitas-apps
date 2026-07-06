import '../../core/utils/result.dart';
import '../entities/module_progress_entity.dart';
import '../repositories/module_progress_repository.dart';

/// Use Case untuk mengambil seluruh daftar progres modul belajar mitigasi.
class GetAllModuleProgressUseCase {
  const GetAllModuleProgressUseCase(this._repository);

  final ModuleProgressRepository _repository;

  Future<Result<List<ModuleProgressEntity>>> call(String userId) async {
    return _repository.getAllProgress(userId);
  }
}
