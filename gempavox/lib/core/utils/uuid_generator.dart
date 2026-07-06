import 'package:uuid/uuid.dart';

/// UuidGenerator — pembuat UUID v4 yang aman untuk GEMPAVOX.
///
/// Digunakan untuk:
///   - `SimulationSessionEntity.id` — setiap sesi harus punya ID unik
///   - `UserProfileEntity.id` — identitas pengguna lokal
///
/// Semua ID bersifat random dan tidak mengandung informasi identitas pengguna.
abstract final class UuidGenerator {
  static const _uuid = Uuid();

  /// Buat UUID v4 acak.
  static String generate() => _uuid.v4();

  /// Buat ID pengguna lokal dengan prefix untuk debug readability.
  static String generateLocalUserId() => 'local_${_uuid.v4()}';

  /// Validasi apakah string adalah UUID v4 yang valid.
  static bool isValid(String value) {
    try {
      return Uuid.isValidUUID(fromString: value);
    } catch (_) {
      return false;
    }
  }
}
