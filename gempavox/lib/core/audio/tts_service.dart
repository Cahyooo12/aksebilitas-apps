import 'package:flutter_tts/flutter_tts.dart';
import 'package:logger/logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider global untuk TtsService.
final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(service.dispose);
  return service;
});

/// TtsService — Wrapper flutter_tts untuk narasi audio-first GEMPAVOX.
///
/// Keputusan desain (PRD 5.1):
///   • Menggunakan TTS bawaan OS (flutter_tts) karena:
///     - Tidak perlu internet (offline-first)
///     - Latensi rendah
///     - Mendukung Bahasa Indonesia (id-ID) secara native
///   • Antrian [speak] bersifat interrupt: narasi baru langsung
///     menghentikan narasi yang sedang berjalan.
///   • Rate, pitch, dan volume bisa dikustomisasi pengguna (Settings).
///
/// Penggunaan:
/// ```dart
/// final tts = ref.read(ttsServiceProvider);
/// await tts.speak('Selamat datang di GEMPAVOX');
/// await tts.stop();
/// ```
class TtsService {
  TtsService() {
    _init();
  }

  final FlutterTts _tts = FlutterTts();
  final _log = Logger(printer: SimplePrinter());

  // Konfigurasi default — bisa diubah via Settings
  static const String _defaultLanguage = 'id-ID';
  static const double _defaultRate = 0.5;    // 0.0 – 1.0 (lambat = lebih jelas)
  static const double _defaultPitch = 1.0;   // 0.5 – 2.0
  static const double _defaultVolume = 1.0;  // 0.0 – 1.0

  bool _isInitialized = false;
  bool _isSpeaking = false;

  bool get isSpeaking => _isSpeaking;

  // ─────────────────────────────────────────────────────────────
  // INISIALISASI
  // ─────────────────────────────────────────────────────────────
  Future<void> _init() async {
    try {
      await _tts.setLanguage(_defaultLanguage);
      await _tts.setSpeechRate(_defaultRate);
      await _tts.setPitch(_defaultPitch);
      await _tts.setVolume(_defaultVolume);

      _tts.setStartHandler(() => _isSpeaking = true);
      _tts.setCompletionHandler(() => _isSpeaking = false);
      _tts.setCancelHandler(() => _isSpeaking = false);
      _tts.setErrorHandler((msg) {
        _isSpeaking = false;
        _log.e('TTS Error: $msg');
      });

      _isInitialized = true;
      _log.i('TtsService initialized (lang: $_defaultLanguage)');
    } catch (e) {
      _log.e('TtsService init failed: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────
  // API PUBLIK
  // ─────────────────────────────────────────────────────────────

  /// Narasikan [text]. Menghentikan narasi sebelumnya jika masih berjalan.
  Future<void> speak(String text) async {
    if (!_isInitialized) await _init();
    if (text.trim().isEmpty) return;

    if (_isSpeaking) await stop();
    _log.d('TTS speak: "$text"');
    await _tts.speak(text);
  }

  /// Hentikan narasi yang sedang berjalan.
  Future<void> stop() async {
    if (_isSpeaking) {
      await _tts.stop();
      _isSpeaking = false;
    }
  }

  /// Jeda sementara (jika didukung platform).
  Future<void> pause() async {
    await _tts.pause();
  }

  /// Atur kecepatan bicara [rate] (0.0 – 1.0).
  Future<void> setRate(double rate) async {
    await _tts.setSpeechRate(rate.clamp(0.1, 1.0));
  }

  /// Atur nada suara [pitch] (0.5 – 2.0).
  Future<void> setPitch(double pitch) async {
    await _tts.setPitch(pitch.clamp(0.5, 2.0));
  }

  /// Atur volume [volume] (0.0 – 1.0).
  Future<void> setVolume(double volume) async {
    await _tts.setVolume(volume.clamp(0.0, 1.0));
  }

  /// Kembalikan daftar bahasa yang tersedia di perangkat.
  Future<List<String>> getAvailableLanguages() async {
    final langs = await _tts.getLanguages;
    return List<String>.from(langs ?? []);
  }

  void dispose() {
    _tts.stop();
  }
}
