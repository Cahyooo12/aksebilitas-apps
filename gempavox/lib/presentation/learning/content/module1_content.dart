import '../../../domain/entities/question_entity.dart';
import 'lesson_section_content.dart';

/// Modul 1 — Apa itu Gempa?
const module1Content = ModuleLessonContent(
  sections: [
    LessonSectionContent(
      id: 'm1_s1',
      title: 'Definisi Gempa Bumi',
      text:
          'Gempa bumi adalah getaran atau guncangan yang terjadi di permukaan bumi '
          'akibat pelepasan energi dari dalam secara tiba-tiba yang menciptakan '
          'gelombang seismik. Sebagian besar gempa bumi disebabkan oleh pelepasan '
          'energi akibat pergeseran lempeng tektonik bumi.',
    ),
    LessonSectionContent(
      id: 'm1_s2',
      title: 'Skala Magnitudo Gempa',
      text:
          'Kekuatan gempa diukur dengan skala Magnitudo. Gempa berkekuatan di '
          'bawah tiga koma nol biasanya tidak terasa. Gempa di atas enam koma nol '
          'dapat menyebabkan kerusakan parah pada gedung dan area pemukiman.',
    ),
    LessonSectionContent(
      id: 'm1_s3',
      title: 'Bahaya Sekunder Gempa',
      text:
          'Selain guncangan fisik, gempa bumi dapat memicu bencana susulan '
          'berbahaya seperti kebakaran akibat kebocoran pipa gas, tanah longsor '
          'di perbukitan, serta tsunami di wilayah pesisir jika pusat gempa '
          'berada di bawah laut.',
    ),
  ],
  miniChallenge: QuestionEntity(
    id: 'm1_mc1',
    type: QuestionType.trueFalse,
    promptText: 'Setiap gempa bumi selalu memicu tsunami.',
    illustrationDescription:
        'Ilustrasi peta pesisir dengan simbol gempa di dasar laut dan tanda tanya '
        'di atas gelombang tsunami, menunjukkan bahwa tsunami tidak selalu terjadi.',
    options: ['Benar', 'Salah'],
    correctOptionIndex: 1,
    explanationText:
        'Tsunami hanya berisiko terjadi jika pusat gempa berada di bawah laut '
        'dengan kedalaman dangkal dan magnitudo besar. Gempa darat atau gempa '
        'kecil umumnya tidak memicu tsunami.',
  ),
  quizQuestions: [
    QuestionEntity(
      id: 'm1_q1',
      type: QuestionType.multipleChoice,
      promptText: 'Apa penyebab utama terjadinya gempa bumi tektonik?',
      illustrationDescription:
          'Ilustrasi dua lempeng tektonik bumi yang saling bergesekan dan '
          'melepaskan energi berupa gelombang seismik.',
      options: [
        'Pergeseran lempeng tektonik bumi',
        'Perubahan cuaca ekstrem',
        'Aktivitas manusia di permukaan',
        'Pasang surut air laut',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Gempa tektonik terjadi akibat pelepasan energi dari pergeseran '
          'lempeng tektonik bumi yang saling bertumbukan atau bergesekan.',
    ),
    QuestionEntity(
      id: 'm1_q2',
      type: QuestionType.multipleChoice,
      promptText:
          'Pada skala berapa magnitudo gempa mulai berpotensi menyebabkan '
          'kerusakan parah pada gedung?',
      illustrationDescription:
          'Ilustrasi skala magnitudo dari rendah ke tinggi dengan gedung retak '
          'pada bagian skala yang lebih tinggi.',
      options: ['Di bawah tiga koma nol', 'Empat koma nol', 'Lima koma nol', 'Di atas enam koma nol'],
      correctOptionIndex: 3,
      explanationText:
          'Gempa di atas enam koma nol Magnitudo dapat menyebabkan kerusakan '
          'parah pada gedung dan area pemukiman.',
    ),
    QuestionEntity(
      id: 'm1_q3',
      type: QuestionType.multipleChoice,
      promptText: 'Manakah yang termasuk bahaya sekunder atau susulan dari gempa bumi?',
      illustrationDescription:
          'Ilustrasi kebakaran akibat kebocoran gas dan tanah longsor di lereng bukit.',
      options: [
        'Kebakaran akibat kebocoran gas',
        'Hujan deras berkepanjangan',
        'Gerhana matahari',
        'Kenaikan suhu global',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Kebakaran akibat kebocoran pipa gas, tanah longsor, dan tsunami '
          'adalah contoh bahaya sekunder yang bisa muncul setelah gempa utama.',
    ),
    QuestionEntity(
      id: 'm1_q4',
      type: QuestionType.trueFalse,
      promptText: 'Ilmuwan saat ini dapat memprediksi secara pasti kapan gempa akan terjadi.',
      illustrationDescription:
          'Ilustrasi seismograf dengan tanda tanya besar di atas garis waktu masa depan.',
      options: ['Benar', 'Salah'],
      correctOptionIndex: 1,
      explanationText:
          'Hingga saat ini, belum ada teknologi yang bisa memprediksi secara '
          'pasti kapan dan di mana gempa akan terjadi. Karena itu, kesiapsiagaan '
          'jauh lebih penting daripada mengandalkan prediksi.',
    ),
  ],
);
