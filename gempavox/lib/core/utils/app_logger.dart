import 'dart:developer' as developer;

/// AppLogger — logger kondisional ramah performa untuk GEMPAVOX.
///
/// Log hanya akan dicetak di mode debug. Pada mode release, kode di dalam
/// blok `assert` otomatis di-strip oleh compiler Flutter, memastikan
/// zero-overhead performa dan pencegahan kebocoran informasi diagnostik.
abstract final class AppLogger {
  /// Cetak log debug (diagnostik biasa).
  static void d(String message, {String tag = 'GEMPAVOX'}) {
    assert(() {
      developer.log(message, name: tag);
      return true;
    }());
  }

  /// Cetak log peringatan (warning).
  static void w(String message, {String tag = 'GEMPAVOX'}) {
    assert(() {
      developer.log('⚠️ WARNING: $message', name: tag);
      return true;
    }());
  }

  /// Cetak log error (kritis) beserta error object & stack trace.
  static void e(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String tag = 'GEMPAVOX',
  }) {
    assert(() {
      developer.log(
        '❌ ERROR: $message',
        name: tag,
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }());
    // Di V2: kirim error ke layanan crash reporting eksternal (misal: Firebase Crashlytics)
  }
}
