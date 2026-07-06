import '../../core/utils/result.dart';
import '../entities/user_profile_entity.dart';

/// Kontrak Repository untuk profil dan pengaturan pengguna.
abstract interface class UserRepository {
  /// Ambil profil pengguna lokal yang aktif.
  Future<Result<UserProfileEntity?>> getProfile();

  /// Simpan atau update profil pengguna.
  Future<Result<void>> saveProfile(UserProfileEntity profile);

  /// Hapus profil pengguna (reset data).
  Future<Result<void>> clearProfile();
}
