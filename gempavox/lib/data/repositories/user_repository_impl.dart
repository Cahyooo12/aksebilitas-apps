import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../local/hive_boxes.dart';

/// Implementasi UserRepository menggunakan HiveBoxes.
class UserRepositoryImpl implements UserRepository {
  @override
  Future<Result<UserProfileEntity?>> getProfile() async {
    try {
      final profile = HiveBoxes.getUserProfile();
      return Result.success(profile);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal mengambil profil pengguna.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveProfile(UserProfileEntity profile) async {
    try {
      await HiveBoxes.saveUserProfile(profile);
      return Result.success(null);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal menyimpan profil pengguna.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<void>> clearProfile() async {
    try {
      await HiveBoxes.clearAll(confirmation: 'CONFIRM_CLEAR_ALL');
      return Result.success(null);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal menghapus profil pengguna.',
          stackTrace: stack,
        ),
      );
    }
  }
}
