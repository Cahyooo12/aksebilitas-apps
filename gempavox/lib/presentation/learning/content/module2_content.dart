import '../../../domain/entities/question_entity.dart';
import 'lesson_section_content.dart';

/// Modul 2 — Sebelum Gempa (Kesiapsiagaan)
const module2Content = ModuleLessonContent(
  sections: [
    LessonSectionContent(
      id: 'm2_s1',
      title: 'Menyusun Tas Siaga Bencana',
      text:
          'Siapkan satu tas siaga bencana berisi air minum, makanan tahan lama, '
          'senter, baterai cadangan, obat-obatan pribadi, peluit, salinan '
          'dokumen penting, dan uang tunai secukupnya. Simpan tas ini di tempat '
          'yang mudah dijangkau, misalnya dekat pintu keluar utama.',
    ),
    LessonSectionContent(
      id: 'm2_s2',
      title: 'Mengamankan Perabotan dan Barang Berat di Rumah',
      text:
          'Kencangkan lemari dan rak besar ke dinding agar tidak roboh saat '
          'guncangan. Letakkan barang berat di rak paling bawah, bukan di rak '
          'paling atas, agar tidak jatuh menimpa penghuni rumah.',
    ),
    LessonSectionContent(
      id: 'm2_s3',
      title: 'Menyepakati Titik Kumpul Keluarga dan Kontak Darurat',
      text:
          'Sepakati bersama keluarga satu titik kumpul aman di luar rumah, '
          'misalnya lapangan terbuka terdekat. Simpan nomor kontak darurat '
          'keluarga dan layanan darurat resmi agar mudah dihubungi kapan saja.',
    ),
  ],
  miniChallenge: QuestionEntity(
    id: 'm2_mc1',
    type: QuestionType.trueFalse,
    promptText: 'Tas siaga bencana sebaiknya disimpan di tempat yang mudah dijangkau.',
    illustrationDescription:
        'Ilustrasi tas siaga bencana diletakkan di dekat pintu keluar rumah, mudah diraih.',
    options: ['Benar', 'Salah'],
    correctOptionIndex: 0,
    explanationText:
        'Tas siaga harus mudah dijangkau, misalnya dekat pintu keluar, agar '
        'dapat langsung dibawa saat evakuasi mendadak.',
  ),
  quizQuestions: [
    QuestionEntity(
      id: 'm2_q1',
      type: QuestionType.multipleChoice,
      promptText: 'Apa saja isi wajib dalam tas siaga bencana?',
      illustrationDescription:
          'Ilustrasi tas berisi air minum, makanan tahan lama, senter, dan obat-obatan.',
      options: [
        'Air minum, makanan tahan lama, senter, dan obat-obatan',
        'Perhiasan dan barang koleksi',
        'Peralatan dapur lengkap',
        'Buku bacaan dan mainan',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Tas siaga bencana berisi kebutuhan dasar bertahan hidup: air, '
          'makanan tahan lama, senter, baterai, obat-obatan, dan dokumen penting.',
    ),
    QuestionEntity(
      id: 'm2_q2',
      type: QuestionType.multipleChoice,
      promptText: 'Bagaimana cara yang tepat mengamankan lemari atau rak di rumah?',
      illustrationDescription:
          'Ilustrasi lemari yang dikencangkan dengan tali pengikat ke dinding.',
      options: [
        'Mengencangkannya ke dinding agar tidak roboh',
        'Meletakkannya di tengah ruangan tanpa pengikat',
        'Menumpuknya setinggi mungkin untuk hemat tempat',
        'Membiarkannya tanpa perubahan',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Lemari dan rak besar perlu dikencangkan ke dinding agar tidak roboh '
          'dan melukai penghuni rumah saat terjadi guncangan.',
    ),
    QuestionEntity(
      id: 'm2_q3',
      type: QuestionType.multipleChoice,
      promptText: 'Mengapa penting menyepakati titik kumpul keluarga sebelum gempa terjadi?',
      illustrationDescription:
          'Ilustrasi anggota keluarga berkumpul di lapangan terbuka setelah gempa.',
      options: [
        'Agar keluarga mudah saling menemukan setelah evakuasi',
        'Agar rumah terlihat lebih rapi',
        'Agar bisa menghemat listrik',
        'Tidak ada manfaat khusus',
      ],
      correctOptionIndex: 0,
      explanationText:
          'Titik kumpul yang disepakati membantu anggota keluarga saling '
          'menemukan dengan cepat dan aman setelah evakuasi darurat.',
    ),
    QuestionEntity(
      id: 'm2_q4',
      type: QuestionType.trueFalse,
      promptText: 'Menyimpan galon air di rak paling atas adalah cara penyimpanan yang aman.',
      illustrationDescription:
          'Ilustrasi galon air berat diletakkan di rak paling atas, berisiko jatuh saat guncangan.',
      options: ['Benar', 'Salah'],
      correctOptionIndex: 1,
      explanationText:
          'Barang berat seperti galon air sebaiknya disimpan di rak paling '
          'bawah, bukan rak atas, agar tidak jatuh menimpa orang saat gempa.',
    ),
  ],
);
