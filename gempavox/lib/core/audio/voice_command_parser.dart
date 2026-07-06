/// VoiceCommandParser — Pengenal perintah suara GEMPAVOX (MVP).
///
/// Keputusan desain (PRD 5.2):
///   • MVP: kosakata tetap (fixed vocabulary), tanpa NLP cloud.
///     Ini cukup karena skenario navigasi GEMPAVOX terbatas & terstruktur.
///   • V2: NLP custom / Wit.ai untuk perintah bebas yang lebih fleksibel.
///   • Matching bersifat fuzzy ringan: lowercase + trim + contains check,
///     sehingga tetap berfungsi meski ada kata sebelum/sesudah perintah.
///
/// Perintah yang dikenali:
///   NAVIGASI  : "buka", "pilih", "pergi"
///   AKSI      : "mulai", "lanjut", "lanjutkan", "ya", "oke", "ok", "benar"
///   NEGATIF   : "tidak", "batal", "stop", "hentikan"
///   ULANG     : "ulangi", "ulang", "ulangi lagi"
///   KEMBALI   : "kembali", "mundur", "keluar"
///   BANTUAN   : "bantuan", "tolong", "help"
///   HOME      : "beranda", "menu utama", "home"
///
/// Penggunaan:
/// ```dart
/// final cmd = VoiceCommandParser.parse('iya mulai simulasi');
/// // cmd == VoiceCommand.affirm
/// ```
enum VoiceCommand {
  /// Navigasi ke item / buka layar.
  navigate,

  /// Konfirmasi / mulai / lanjutkan.
  affirm,

  /// Tolak / batalkan / berhenti.
  deny,

  /// Ulangi narasi terakhir.
  repeat,

  /// Kembali ke layar sebelumnya.
  back,

  /// Tampilkan bantuan.
  help,

  /// Kembali ke Beranda.
  home,

  /// Tidak dikenali — abaikan atau minta ulangi.
  unknown,
}

/// Hasil parsing perintah suara.
class ParsedCommand {
  const ParsedCommand({
    required this.command,
    this.rawText = '',
    this.confidence = 1.0,
  });

  final VoiceCommand command;

  /// Teks asli yang diucapkan pengguna.
  final String rawText;

  /// Estimasi keyakinan pengenalan (0.0–1.0). Saat ini selalu 1.0 di MVP.
  final double confidence;

  bool get isUnknown => command == VoiceCommand.unknown;

  @override
  String toString() =>
      'ParsedCommand(command: $command, raw: "$rawText", conf: $confidence)';
}

/// Parser statis — tidak perlu instansiasi.
abstract final class VoiceCommandParser {
  // ─────────────────────────────────────────────────────────────
  // KOSAKATA TETAP
  // ─────────────────────────────────────────────────────────────
  static const Map<VoiceCommand, List<String>> _vocabulary = {
    VoiceCommand.navigate: ['buka', 'pilih', 'pergi ke', 'masuk'],
    VoiceCommand.affirm: [
      'mulai', 'lanjut', 'lanjutkan', 'ya', 'iya', 'oke', 'ok',
      'benar', 'setuju', 'konfirmasi', 'start', 'next',
    ],
    VoiceCommand.deny: [
      'tidak', 'batal', 'batalkan', 'stop', 'hentikan', 'no',
      'jangan', 'cancel',
    ],
    VoiceCommand.repeat: [
      'ulangi', 'ulang', 'ulangi lagi', 'repeat', 'dengarkan lagi',
      'putar ulang',
    ],
    VoiceCommand.back: [
      'kembali', 'mundur', 'keluar', 'back', 'sebelumnya',
      'balik', 'balik lagi',
    ],
    VoiceCommand.help: [
      'bantuan', 'tolong', 'help', 'bantu', 'petunjuk',
    ],
    VoiceCommand.home: [
      'beranda', 'menu utama', 'home', 'halaman utama',
      'awal', 'kembali ke beranda',
    ],
  };

  // ─────────────────────────────────────────────────────────────
  // PARSE
  // ─────────────────────────────────────────────────────────────

  /// Parse [rawText] menjadi [ParsedCommand].
  ///
  /// Algoritma: normalize → iterasi kosakata secara urutan prioritas
  /// (navigate terakhir karena paling generik).
  static ParsedCommand parse(String rawText) {
    final normalized = _normalize(rawText);
    if (normalized.isEmpty) {
      return ParsedCommand(command: VoiceCommand.unknown, rawText: rawText);
    }

    // Urutan pengecekan: spesifik dulu, generik terakhir
    const checkOrder = [
      VoiceCommand.home,
      VoiceCommand.back,
      VoiceCommand.repeat,
      VoiceCommand.help,
      VoiceCommand.affirm,
      VoiceCommand.deny,
      VoiceCommand.navigate,
    ];

    for (final cmd in checkOrder) {
      final keywords = _vocabulary[cmd] ?? [];
      for (final kw in keywords) {
        if (normalized.contains(kw)) {
          return ParsedCommand(
            command: cmd,
            rawText: rawText,
            confidence: 1.0,
          );
        }
      }
    }

    return ParsedCommand(command: VoiceCommand.unknown, rawText: rawText);
  }

  /// Normalisasi teks: lowercase, trim, hapus tanda baca dasar.
  static String _normalize(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[.,!?;:]'), '');
  }

  /// Kembalikan semua keyword yang dikenali (untuk debugging / testing).
  static List<String> allKeywords() {
    return _vocabulary.values.expand((kws) => kws).toList();
  }
}
