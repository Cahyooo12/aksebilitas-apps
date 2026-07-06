/// Tahap di dalam satu lesson (modul) Belajar Mitigasi.
///
/// Urutan tetap dan sama untuk semua modul:
///   explanation → miniChallenge → quiz → evaluation
enum LessonStep {
  /// Membaca/mendengarkan section penjelasan materi.
  explanation,

  /// Mini challenge — satu pertanyaan cepat berisiko rendah.
  miniChallenge,

  /// Kuis akhir modul (multiple choice / true-false).
  quiz,

  /// Layar hasil: skor, lulus/tidak, review jawaban salah.
  evaluation,
}
