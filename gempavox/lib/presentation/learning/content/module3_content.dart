import '../../../domain/entities/question_entity.dart';
import 'lesson_section_content.dart';

/// Modul 3 — Saat Gempa (Tindakan Darurat)
const module3Content = ModuleLessonContent(
  sections: [
    LessonSectionContent(
      id: 'm3_s1',
      title: 'Teknik Drop, Cover, Hold On',
      text:
          'Saat guncangan terasa, segera lakukan tiga langkah: Drop, jatuhkan '
          'diri ke posisi merangkak agar tidak terjatuh. Cover, lindungi kepala '
          'dan leher di bawah meja kokoh. Hold On, berpegangan erat pada kaki '
          'meja sampai guncangan benar-benar berhenti.',
    ),
    LessonSectionContent(
      id: 'm3_s2',
      title: 'Tindakan di Dalam Gedung Bertingkat',
      text:
          'Jika berada di gedung bertingkat, jauhi jendela kaca dan segera '
          'berlindung di bawah meja kokoh. Jangan pernah menggunakan lift saat '
          'gempa karena listrik dapat terputus sewaktu-waktu dan membuat Anda '
          'terjebak di dalamnya.',
    ),
    LessonSectionContent(
      id: 'm3_s3',
      title: 'Tindakan di Luar Ruangan dan di Dalam Kendaraan',
      text:
          'Jika berada di luar ruangan, menjauhlah dari bangunan, tiang '
          'listrik, dan pohon besar yang berisiko roboh. Jika sedang '
          'mengendarai mobil, segera menepi dengan aman dan tetap berada di '
          'dalam mobil sampai guncangan berhenti.',
    ),
  ],
  miniChallenge: QuestionEntity(
    id: 'm3_mc1',
    type: QuestionType.multipleChoice,
    promptText: 'Apa langkah pertama yang harus dilakukan saat merasakan guncangan gempa?',
    illustrationDescription:
        'Ilustrasi seseorang segera merunduk dan berlindung di bawah meja saat lantai bergetar.',
    options: [
      'Berlari keluar secepat mungkin',
      'Merunduk dan berlindung di bawah meja kokoh',
      'Berdiri diam menunggu guncangan berhenti',
      'Menelepon keluarga terlebih dahulu',
    ],
    correctOptionIndex: 1,
    explanationText:
        'Langkah pertama adalah Drop dan Cover — segera merunduk dan '
        'berlindung di bawah meja kokoh untuk melindungi kepala dari benda jatuh.',
  ),
  quizQuestions: [
    QuestionEntity(
      id: 'm3_q1',
      type: QuestionType.multipleChoice,
      promptText: 'Apa urutan yang benar dalam teknik Drop, Cover, Hold On?',
      illustrationDescription:
          'Ilustrasi tiga tahap berurutan: merunduk, berlindung di bawah meja, lalu berpegangan erat.',
      options: [
        'Hold On, Cover, Drop',
        'Cover, Drop, Hold On',
        'Drop, Cover, Hold On',
        'Drop, Hold On, Cover',
      ],
      correctOptionIndex: 2,
      explanationText:
          'Urutan yang benar adalah Drop (merunduk), Cover (berlindung), '
          'lalu Hold On (berpegangan erat) sampai guncangan berhenti.',
    ),
    QuestionEntity(
      id: 'm3_q2',
      type: QuestionType.multipleChoice,
      promptText: 'Mengapa lift tidak boleh digunakan saat gempa terjadi?',
      illustrationDescription:
          'Ilustrasi lift berhenti mendadak akibat listrik terputus, dengan orang terjebak di dalamnya.',
      options: [
        'Karena listrik dapat terputus dan membuat Anda terjebak',
        'Karena lift terlalu lambat',
        'Karena lift hanya untuk barang',
        'Tidak ada alasan khusus',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Saat gempa, listrik bisa terputus sewaktu-waktu sehingga lift '
          'berisiko berhenti mendadak dan membuat penumpang terjebak.',
    ),
    QuestionEntity(
      id: 'm3_q3',
      type: QuestionType.multipleChoice,
      promptText: 'Apa yang sebaiknya dilakukan jika gempa terjadi saat Anda mengendarai mobil?',
      illustrationDescription:
          'Ilustrasi mobil menepi ke bahu jalan yang aman, jauh dari jembatan dan tiang listrik.',
      options: [
        'Menepi dengan aman dan tetap di dalam mobil',
        'Berhenti mendadak di tengah jalan',
        'Mempercepat laju kendaraan',
        'Keluar dari mobil yang masih melaju',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Menepi dengan aman menjauhi jembatan atau tiang listrik, lalu tetap '
          'di dalam mobil, adalah tindakan paling aman saat berkendara ketika gempa terjadi.',
    ),
    QuestionEntity(
      id: 'm3_q4',
      type: QuestionType.trueFalse,
      promptText: 'Berlari keluar gedung saat guncangan besar sedang terjadi adalah tindakan paling aman.',
      illustrationDescription:
          'Ilustrasi orang berlari di tangga saat guncangan besar, berisiko tertimpa reruntuhan.',
      options: ['Benar', 'Salah'],
      correctOptionIndex: 1,
      explanationText:
          'Berlari saat guncangan besar justru berisiko membuat Anda '
          'terjatuh atau tertimpa reruntuhan. Lebih aman berlindung di tempat '
          'sampai guncangan mereda, baru kemudian evakuasi.',
    ),
  ],
);
