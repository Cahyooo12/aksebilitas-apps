import '../../../domain/entities/question_entity.dart';
import 'lesson_section_content.dart';

/// Modul 4 — Setelah Gempa (Pemulihan)
const module4Content = ModuleLessonContent(
  sections: [
    LessonSectionContent(
      id: 'm4_s1',
      title: 'Memeriksa Diri dan Sekitar Sebelum Bergerak',
      text:
          'Setelah guncangan berhenti, periksa dahulu apakah diri Anda dan '
          'orang di sekitar mengalami cedera. Jangan bergerak terburu-buru. '
          'Kenakan alas kaki agar terhindar dari pecahan kaca atau puing yang berserakan.',
    ),
    LessonSectionContent(
      id: 'm4_s2',
      title: 'Mengenali Bahaya Susulan',
      text:
          'Waspadai bau gas bocor, kabel listrik terkelupas, dan retakan pada '
          'dinding atau langit-langit bangunan. Jangan menyalakan listrik atau '
          'korek api jika tercium bau gas, karena percikan kecil dapat memicu ledakan.',
    ),
    LessonSectionContent(
      id: 'm4_s3',
      title: 'Evakuasi ke Titik Kumpul dan Mencari Informasi Resmi',
      text:
          'Segera menuju titik kumpul yang telah disepakati bersama keluarga. '
          'Dengarkan informasi resmi dari BMKG atau BNPB melalui radio atau '
          'aplikasi resmi, dan waspadai kemungkinan gempa susulan.',
    ),
  ],
  miniChallenge: QuestionEntity(
    id: 'm4_mc1',
    type: QuestionType.trueFalse,
    promptText:
        'Setelah gempa berhenti, Anda harus segera menyalakan listrik dan lampu '
        'untuk memastikan keamanan rumah.',
    illustrationDescription:
        'Ilustrasi saklar listrik dengan tanda peringatan karena tercium bau gas di sekitar rumah.',
    options: ['Benar', 'Salah'],
    correctOptionIndex: 1,
    explanationText:
        'Menyalakan listrik terlalu cepat berisiko memicu percikan api jika '
        'ada kebocoran gas. Periksa dahulu tanda-tanda bahaya sebelum menyalakan listrik.',
  ),
  quizQuestions: [
    QuestionEntity(
      id: 'm4_q1',
      type: QuestionType.multipleChoice,
      promptText: 'Apa langkah pertama yang sebaiknya dilakukan setelah guncangan gempa berhenti?',
      illustrationDescription:
          'Ilustrasi seseorang memeriksa dirinya sendiri dan orang di sekitarnya sebelum bergerak.',
      options: [
        'Memeriksa diri dan sekitar sebelum bergerak',
        'Langsung berlari sekencang mungkin keluar rumah',
        'Membersihkan rumah terlebih dahulu',
        'Menghubungi semua kontak di ponsel',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Periksa dahulu kondisi diri dan orang sekitar, kenakan alas kaki, '
          'baru bergerak dengan hati-hati menghindari puing yang berserakan.',
    ),
    QuestionEntity(
      id: 'm4_q2',
      type: QuestionType.multipleChoice,
      promptText: 'Manakah yang merupakan tanda bahaya struktural pada bangunan pasca-gempa?',
      illustrationDescription:
          'Ilustrasi retakan besar pada dinding dan langit-langit bangunan.',
      options: [
        'Retakan besar pada dinding atau langit-langit',
        'Cat dinding yang memudar',
        'Debu tipis di lantai',
        'Suara AC yang berisik',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Retakan besar pada dinding, langit-langit, atau tiang bangunan '
          'adalah tanda bahaya struktural yang harus segera dihindari dan dilaporkan.',
    ),
    QuestionEntity(
      id: 'm4_q3',
      type: QuestionType.multipleChoice,
      promptText: 'Dari mana sebaiknya Anda mencari informasi resmi pasca-gempa?',
      illustrationDescription:
          'Ilustrasi radio dan ponsel menampilkan logo resmi BMKG dan BNPB.',
      options: [
        'BMKG atau BNPB melalui radio atau aplikasi resmi',
        'Pesan berantai yang belum jelas sumbernya',
        'Tebakan tetangga',
        'Media sosial tanpa sumber jelas',
      ],
      correctOptionIndex: 0,
      explanationText:
          'BMKG dan BNPB adalah sumber informasi resmi yang paling akurat '
          'untuk perkembangan situasi dan potensi gempa susulan.',
    ),
    QuestionEntity(
      id: 'm4_q4',
      type: QuestionType.trueFalse,
      promptText: 'Gempa susulan tidak mungkin terjadi setelah gempa utama berlangsung.',
      illustrationDescription:
          'Ilustrasi garis waktu menunjukkan gempa utama diikuti beberapa guncangan lebih kecil.',
      options: ['Benar', 'Salah'],
      correctOptionIndex: 1,
      explanationText:
          'Gempa susulan sangat mungkin terjadi setelah gempa utama, kadang '
          'dalam hitungan menit hingga beberapa hari. Tetap waspada dan siaga.',
    ),
  ],
);
