/// Tipe pertanyaan yang didukung Quiz Engine (Stage 1).
enum QuestionType {
  /// Pilihan ganda — 3-4 opsi jawaban.
  multipleChoice,

  /// Benar / Salah — selalu tepat 2 opsi ("Benar", "Salah").
  trueFalse,
}

/// Satu pertanyaan kuis atau mini-challenge.
///
/// Konten statis (bukan disimpan di Hive) — didefinisikan sebagai `const`
/// di `lib/presentation/learning/content/`. Hanya *hasil pengerjaan*
/// ([QuizAttemptEntity]) yang dipersist.
class QuestionEntity {
  const QuestionEntity({
    required this.id,
    required this.type,
    required this.promptText,
    required this.illustrationDescription,
    required this.options,
    required this.correctOptionIndex,
    required this.explanationText,
  });

  final String id;
  final QuestionType type;

  /// Teks pertanyaan (dinarasikan via TTS).
  final String promptText;

  /// Deskripsi ilustrasi dalam bentuk teks kaya untuk Semantics — pengganti
  /// aset gambar biner (tidak tersedia), sekaligus konten audio-first.
  final String illustrationDescription;

  /// Opsi jawaban. Untuk [QuestionType.trueFalse] selalu `['Benar', 'Salah']`.
  final List<String> options;

  /// Index opsi yang benar di [options].
  final int correctOptionIndex;

  /// Penjelasan jawaban benar, ditampilkan/dinarasikan saat review jawaban salah.
  final String explanationText;
}
