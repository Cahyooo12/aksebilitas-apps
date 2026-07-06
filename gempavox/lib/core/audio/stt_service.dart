import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Provider global untuk SttService.
final sttServiceProvider = Provider<SttService>((ref) {
  final service = SttService();
  ref.onDispose(service.dispose);
  return service;
});

/// Status mendengarkan STT.
enum SttStatus { idle, initializing, listening, notAvailable }

/// SttService — Wrapper speech_to_text untuk input suara GEMPAVOX.
///
/// Keputusan desain (PRD 5.1 & 5.2):
///   • Menggunakan STT bawaan OS (speech_to_text) karena:
///     - Offline-capable (di banyak perangkat Android modern)
///     - Tidak perlu API key/biaya cloud
///     - Privacy-friendly
///   • Bahasa target: Bahasa Indonesia (id-ID)
///   • Hasil STT diteruskan ke [VoiceCommandParser] untuk dikenali
///     sebagai perintah navigasi (buka, mulai, ulangi, kembali, dll.)
///   • Error handling: jika STT tidak tersedia (device lama), aplikasi
///     tetap berfungsi via touch-first sebagai fallback.
///
/// Penggunaan:
/// ```dart
/// final stt = ref.read(sttServiceProvider);
/// await stt.startListening(onResult: (text) => handleCommand(text));
/// await stt.stopListening();
/// ```
class SttService {
  SttService();

  final _speech = stt.SpeechToText();
  final _log = Logger(printer: SimplePrinter());

  bool _isAvailable = false;
  SttStatus _status = SttStatus.idle;

  // Cache callback untuk penanganan robust jika sesi mati tanpa finalResult flag
  void Function(String text)? _currentOnResult;
  void Function(String text)? _currentOnFinal;
  String _lastRecognizedWords = '';

  bool get isAvailable => _isAvailable;
  SttStatus get status => _status;
  bool get isListening => _status == SttStatus.listening;

  // ─────────────────────────────────────────────────────────────
  // INISIALISASI
  // ─────────────────────────────────────────────────────────────

  /// Inisialisasi STT. Panggil sebelum [startListening].
  /// Mengembalikan [true] jika STT tersedia di perangkat.
  Future<bool> initialize() async {
    if (_isAvailable) return true;
    _status = SttStatus.initializing;

    try {
      _isAvailable = await _speech.initialize(
        onStatus: _onStatus,
        onError: _onError,
      );

      if (_isAvailable) {
        _log.i('SttService initialized — STT available');
        _status = SttStatus.idle;
      } else {
        _log.w('SttService: STT not available on this device');
        _status = SttStatus.notAvailable;
      }
    } catch (e) {
      _log.e('SttService init error: $e');
      _status = SttStatus.notAvailable;
    }

    return _isAvailable;
  }

  // ─────────────────────────────────────────────────────────────
  // API PUBLIK
  // ─────────────────────────────────────────────────────────────

  /// Mulai mendengarkan. Hasil disampaikan via [onResult].
  ///
  /// [onResult] dipanggil dengan teks yang dikenali (bisa sementara/partial).
  /// [onFinal] dipanggil dengan hasil akhir saat sesi selesai.
  Future<void> startListening({
    required void Function(String text) onResult,
    void Function(String text)? onFinal,
    Duration listenFor = const Duration(seconds: 10),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    if (!_isAvailable) {
      final ok = await initialize();
      if (!ok) {
        _log.w('Cannot start listening — STT not available');
        return;
      }
    }

    if (_speech.isListening) {
      await stopListening();
    }

    _currentOnResult = onResult;
    _currentOnFinal = onFinal;
    _lastRecognizedWords = '';

    _status = SttStatus.listening;
    await _speech.listen(
      onResult: (result) {
        _lastRecognizedWords = result.recognizedWords;
        if (_currentOnResult != null) {
          _currentOnResult!(_lastRecognizedWords);
        }
        if (result.finalResult && _currentOnFinal != null) {
          _currentOnFinal!(_lastRecognizedWords);
          _currentOnFinal = null; // prevent double trigger
        }
        _log.d('STT result (final=${result.finalResult}): "$_lastRecognizedWords"');
      },
      listenFor: listenFor,
      pauseFor: pauseFor,
      partialResults: true,
      localeId: 'id-ID',
      cancelOnError: false,
      listenMode: stt.ListenMode.confirmation,
    );
  }

  /// Hentikan sesi mendengarkan.
  Future<void> stopListening() async {
    await _speech.stop();
    _status = SttStatus.idle;
    // Paksa trigger final callback dengan kata terakhir jika dihentikan manual
    if (_currentOnFinal != null) {
      _currentOnFinal!(_lastRecognizedWords);
      _currentOnFinal = null;
    }
  }

  /// Batalkan sesi mendengarkan (tanpa proses hasil).
  Future<void> cancelListening() async {
    await _speech.cancel();
    _status = SttStatus.idle;
    _currentOnFinal = null; // batalkan callback
  }

  // ─────────────────────────────────────────────────────────────
  // INTERNAL CALLBACKS
  // ─────────────────────────────────────────────────────────────
  void _onStatus(String status) {
    _log.d('STT status: $status');
    if (status == 'notListening' || status == 'done') {
      _status = SttStatus.idle;
      // Jika session selesai tetapi onFinal belum dipicu (misal karena timeout dari OS)
      if (_currentOnFinal != null) {
        _currentOnFinal!(_lastRecognizedWords);
        _currentOnFinal = null;
      }
    }
  }

  void _onError(dynamic error) {
    _log.e('STT error: $error');
    _status = SttStatus.idle;
    // Jika terjadi error, paksa panggil onFinal agar UI tidak stuck
    if (_currentOnFinal != null) {
      _currentOnFinal!(_lastRecognizedWords);
      _currentOnFinal = null;
    }
  }

  void dispose() {
    _speech.stop();
    _speech.cancel();
  }
}
