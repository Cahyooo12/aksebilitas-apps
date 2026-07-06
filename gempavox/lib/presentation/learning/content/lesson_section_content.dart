import '../../../domain/entities/question_entity.dart';

/// Satu section penjelasan di dalam tahap [LessonStep.explanation] sebuah modul.
class LessonSectionContent {
  const LessonSectionContent({
    required this.id,
    required this.title,
    required this.text,
  });

  final String id;
  final String title;
  final String text;
}

/// Seluruh konten statis satu modul: section penjelasan, satu mini-challenge,
/// dan daftar pertanyaan kuis akhir modul.
class ModuleLessonContent {
  const ModuleLessonContent({
    required this.sections,
    required this.miniChallenge,
    required this.quizQuestions,
  });

  final List<LessonSectionContent> sections;
  final QuestionEntity miniChallenge;
  final List<QuestionEntity> quizQuestions;
}
