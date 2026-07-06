/// Hierarki Failure GEMPAVOX.
///
/// Semua error di seluruh lapisan domain dan data direpresentasikan
/// sebagai subclass `Failure`. UI layer hanya perlu match terhadap
/// sealed class ini — tidak perlu tahu detail implementasi storage/network.
library;

/// Base class untuk semua failure di GEMPAVOX.
sealed class Failure {
  const Failure({required this.message, this.code, this.stackTrace});

  final String message;
  final String? code;
  final StackTrace? stackTrace;

  @override
  String toString() => '${runtimeType}(message: $message, code: $code)';
}

// ─────────────────────────────────────────────────────────────
// KONKRET FAILURES
// ─────────────────────────────────────────────────────────────

/// Error saat membaca/menulis ke Hive local storage.
final class LocalStorageFailure extends Failure {
  const LocalStorageFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

/// Error validasi — data tidak valid (misal: ID kosong, nilai di luar range).
final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    required this.field,
    super.code,
  });

  /// Nama field yang gagal validasi.
  final String field;
}

/// Error network (untuk V2 — cloud sync, BMKG API).
final class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code,
    this.statusCode,
    super.stackTrace,
  });

  final int? statusCode;
}

/// Error audio — TTS gagal inisialisasi atau STT tidak tersedia.
final class AudioFailure extends Failure {
  const AudioFailure({
    required super.message,
    required this.type,
    super.code,
  });

  final AudioFailureType type;
}

enum AudioFailureType { ttsInitFailed, sttUnavailable, sttPermissionDenied }

/// Error deserialisasi — data di Hive korupsi atau skema tidak kompatibel.
final class DeserializationFailure extends Failure {
  const DeserializationFailure({
    required super.message,
    required this.entityType,
    super.stackTrace,
  });

  final String entityType;
}

/// Error yang tidak diketahui — tangkap semua kasus tak terduga.
final class UnknownFailure extends Failure {
  const UnknownFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

// ─────────────────────────────────────────────────────────────
// EXTENSION: NARASI UNTUK UI
// ─────────────────────────────────────────────────────────────

extension FailureNarration on Failure {
  /// Teks narasi TTS yang ramah pengguna untuk tiap jenis failure.
  String get userNarration => switch (this) {
        LocalStorageFailure() =>
          'Gagal menyimpan data. Coba tutup dan buka ulang aplikasi.',
        ValidationFailure(:final field) =>
          'Data tidak valid pada field $field. Periksa kembali isian Anda.',
        NetworkFailure() =>
          'Koneksi internet bermasalah. Periksa jaringan Anda dan coba lagi.',
        AudioFailure(:final type) => switch (type) {
            AudioFailureType.ttsInitFailed =>
              'Layanan suara gagal dimulai. Periksa pengaturan aksesibilitas perangkat.',
            AudioFailureType.sttUnavailable =>
              'Perintah suara tidak tersedia di perangkat ini. Gunakan sentuhan layar.',
            AudioFailureType.sttPermissionDenied =>
              'Izin mikrofon diperlukan untuk perintah suara. Buka pengaturan aplikasi.',
          },
        DeserializationFailure() =>
          'Data rusak. Beberapa informasi mungkin tidak dapat ditampilkan.',
        UnknownFailure() =>
          'Terjadi kesalahan tidak terduga. Coba lagi atau hubungi dukungan.',
      };
}
