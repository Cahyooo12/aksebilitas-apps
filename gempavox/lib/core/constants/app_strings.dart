/// AppStrings — Semua string narasi TTS GEMPAVOX di satu tempat.
///
/// Keputusan desain:
///   • Memusatkan semua string narasi memudahkan:
///     - Lokalisasi ke bahasa lain (i18n V2)
///     - A/B testing narasi tanpa rebuild
///     - Audit konsistensi pesan audio
///   • Format: kalimat pendek, jeda alami antar opsi dengan ". "
///   • Semua nomor ditulis dengan kata (satu, dua) bukan angka (1, 2)
///     agar TTS membacanya benar
abstract final class AppStrings {
  // ─────────────────────────────────────────────────────────────
  // ONBOARDING
  // ─────────────────────────────────────────────────────────────
  static const onboardingWelcome =
      'Selamat datang di GEMPAVOX. '
      'Aplikasi ini dirancang khusus untuk digunakan dengan suara. '
      'Tidak perlu melihat layar. '
      'Ketuk layar mana saja atau ucapkan perintah untuk mulai.';

  static const onboardingAudioSetup =
      'Mari atur kecepatan suara yang nyaman untuk Anda. '
      'Geser slider atau ucapkan cepat atau lambat. '
      'Ketuk tombol uji suara untuk mendengarkan hasilnya.';

  static const onboardingVoiceTest =
      'Sekarang kita akan mencoba perintah suara. '
      'Ucapkan kata mulai ketika Anda siap. '
      'Saya sedang mendengarkan.';

  static const onboardingVoiceSuccess =
      'Bagus! Perintah suara berhasil dikenali. '
      'Anda siap menggunakan GEMPAVOX.';

  static const onboardingProfile =
      'Langkah terakhir. '
      'Apa nama panggilan Anda? '
      'Ini akan digunakan untuk personalisasi narasi. '
      'Ucapkan nama Anda atau ketuk tombol lewati.';

  static const onboardingComplete =
      'Selamat! Pengaturan selesai. '
      'GEMPAVOX siap digunakan. '
      'Selamat berlatih kesiapsiagaan gempa.';

  // ─────────────────────────────────────────────────────────────
  // HOME
  // ─────────────────────────────────────────────────────────────
  static const homeNarration =
      'Beranda GEMPAVOX. '
      'Lima menu tersedia. '
      'Satu: Belajar Mitigasi. '
      'Dua: Simulasi Gempa. '
      'Tiga: Hasil dan Progress. '
      'Empat: Pusat Informasi. '
      'Lima: Pengaturan. '
      'Ucapkan nama menu atau nomor untuk memilih.';

  static String homeWithProgress(String name, int completed, int total) =>
      'Selamat datang${name.isNotEmpty ? ", $name" : ""}. '
      'Anda sudah menyelesaikan $completed dari $total modul. '
      'Lima menu tersedia. '
      'Satu: Belajar Mitigasi. '
      'Dua: Simulasi Gempa. '
      'Tiga: Hasil dan Progress. '
      'Empat: Pusat Informasi. '
      'Lima: Pengaturan.';

  // ─────────────────────────────────────────────────────────────
  // LEARNING
  // ─────────────────────────────────────────────────────────────
  static const learningNarration =
      'Belajar Mitigasi. '
      'Empat modul tersedia secara berurutan. '
      'Satu: Apa itu Gempa. '
      'Dua: Sebelum Gempa. '
      'Tiga: Saat Gempa. '
      'Empat: Setelah Gempa. '
      'Selesaikan modul secara berurutan. '
      'Ketuk modul pertama untuk memulai.';

  static String moduleLockedNarration(String moduleName, String prerequisite) =>
      'Modul $moduleName terkunci. '
      'Selesaikan modul $prerequisite terlebih dahulu.';

  static String moduleCompletedNarration(String moduleName) =>
      'Modul $moduleName sudah selesai. '
      'Ketuk untuk mendengarkan ulang.';

  // ─────────────────────────────────────────────────────────────
  // MODULE CONTENT
  // ─────────────────────────────────────────────────────────────
  static String moduleContentNarration(String title, int section, int total) =>
      'Modul $title. '
      'Section $section dari $total. '
      'Narasi sedang diputar. '
      'Ucapkan ulangi, lanjut, atau kembali untuk kontrol.';

  // ─────────────────────────────────────────────────────────────
  // MINI CHALLENGE & QUIZ
  // ─────────────────────────────────────────────────────────────
  static String miniChallengeNarration(
    String illustrationDescription,
    String promptText,
    List<String> options,
  ) {
    final choiceText = options
        .asMap()
        .entries
        .map((e) => '${_indexToLetter(e.key)}: ${e.value}')
        .join('. ');
    return 'Tantangan singkat. '
        '$illustrationDescription. '
        '$promptText. '
        'Pilihan tersedia: $choiceText. '
        'Ucapkan huruf pilihan atau jawaban Anda.';
  }

  static String quizQuestionNarration(
    int index,
    int total,
    String illustrationDescription,
    String promptText,
    List<String> options,
  ) {
    final choiceText = options
        .asMap()
        .entries
        .map((e) => '${_indexToLetter(e.key)}: ${e.value}')
        .join('. ');
    return 'Pertanyaan kuis $index dari $total. '
        '$illustrationDescription. '
        '$promptText. '
        'Pilihan tersedia: $choiceText. '
        'Ucapkan huruf pilihan atau jawaban Anda.';
  }

  static String quizResultNarration(int score, bool passed) => passed
      ? 'Kuis selesai. Skor Anda: $score persen. Selamat, Anda lulus!'
      : 'Kuis selesai. Skor Anda: $score persen. Anda belum lulus. '
          'Ambang batas kelulusan adalah tujuh puluh persen. '
          'Anda bisa mencoba lagi kapan saja.';

  static String quizReviewNarration(
    String promptText,
    String yourAnswer,
    String correctAnswer,
    String explanationText,
  ) =>
      'Pertanyaan: $promptText. '
      'Jawaban Anda: $yourAnswer, kurang tepat. '
      'Jawaban benar: $correctAnswer. '
      '$explanationText';

  // ─────────────────────────────────────────────────────────────
  // SIMULATION
  // ─────────────────────────────────────────────────────────────
  static const simulationNarration =
      'Simulasi Gempa. '
      'Pilih level latihan. '
      'Level satu: Gempa dalam ruangan. Tersedia. '
      'Level dua: Gempa luar ruangan. Tersedia. '
      'Level tiga hingga lima segera hadir. '
      'Ketuk atau ucapkan nomor level untuk memilih.';

  static String simulationConfirm(String levelName) =>
      'Simulasi $levelName akan segera dimulai. '
      'Ucapkan ya untuk konfirmasi atau batal untuk membatalkan.';

  static String simulationNode(String narration, List<String> choices) {
    final choiceText = choices
        .asMap()
        .entries
        .map((e) => '${_indexToLetter(e.key)}: ${e.value}')
        .join('. ');
    return '$narration. '
        'Pilihan tersedia: $choiceText. '
        'Ucapkan nama pilihan untuk memilih.';
  }

  static String _indexToLetter(int index) =>
      String.fromCharCode('A'.codeUnitAt(0) + index);

  static String simulationFeedbackCorrect(String choiceName) =>
      'Tepat! Memilih $choiceName adalah tindakan yang benar. Lanjutkan.';

  static String simulationFeedbackWrong(String choiceName, String reason) =>
      'Kurang tepat. Memilih $choiceName karena $reason. '
      'Ingat untuk sesi berikutnya.';

  static String simulationResult(int score, String outcome) =>
      'Simulasi selesai. '
      'Skor Anda: $score persen. '
      'Hasil: $outcome. '
      'Terima kasih sudah berlatih kesiapsiagaan gempa.';

  // ─────────────────────────────────────────────────────────────
  // PROGRESS
  // ─────────────────────────────────────────────────────────────
  static const progressNarration =
      'Hasil dan Progress. '
      'Halaman ini menampilkan pencapaian belajar Anda. '
      'Bagian pertama: ringkasan statistik. '
      'Bagian kedua: progres modul belajar. '
      'Bagian ketiga: riwayat simulasi gempa.';

  static String progressSummary(int modules, int sessions, int avgScore) =>
      'Anda telah menyelesaikan $modules modul dan $sessions simulasi. '
      'Rata-rata skor simulasi: $avgScore persen.';

  // ─────────────────────────────────────────────────────────────
  // INFO CENTER
  // ─────────────────────────────────────────────────────────────
  static const infoCenterNarration =
      'Pusat Informasi. '
      'Halaman ini berisi tips keselamatan gempa dan kontak darurat. '
      'Ketuk nomor telepon untuk menghubungi langsung.';

  static String emergencyCallConfirm(String name, String number) =>
      'Menelepon $name, nomor $number. '
      'Ketuk konfirmasi untuk melanjutkan.';

  // ─────────────────────────────────────────────────────────────
  // SETTINGS
  // ─────────────────────────────────────────────────────────────
  static const settingsNarration =
      'Pengaturan aksesibilitas. '
      'Di sini Anda dapat mengatur kecepatan suara, nada, dan volume. '
      'Ada juga toggle mode kontras tinggi dan reset onboarding.';

  static String settingsSaved(String settingName) =>
      'Pengaturan $settingName berhasil disimpan.';

  // ─────────────────────────────────────────────────────────────
  // GENERIC ERROR & FEEDBACK
  // ─────────────────────────────────────────────────────────────
  static const loadingNarration = 'Memuat data, mohon tunggu sebentar.';
  static const emptyProgress = 'Belum ada data progres. Mulai belajar untuk melihat hasilnya.';
  static const emptySimulations = 'Belum ada riwayat simulasi. Mulai latihan pertama Anda.';
  static const featureLocked = 'Fitur ini belum tersedia di versi ini. Akan hadir segera.';
  static const backAction = 'Kembali ke layar sebelumnya.';
  static const repeatAction = 'Mengulangi narasi layar ini.';
}
