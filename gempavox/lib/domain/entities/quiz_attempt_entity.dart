import 'package:equatable/equatable.dart';

import 'module_progress_entity.dart';

/// Entity hasil satu pengerjaan kuis modul.
///
/// Satu record per percobaan (attempt) — pengguna bisa mengulang kuis,
/// setiap percobaan disimpan sebagai record terpisah di
/// `gempavox_quiz_attempts` (lihat `HiveBoxes`).
class QuizAttemptEntity extends Equatable {
  const QuizAttemptEntity({
    required this.id,
    required this.userId,
    required this.moduleId,
    this.answers = const [],
    this.score = 0,
    this.passed = false,
    this.startedAt,
    this.completedAt,
  });

  final String id;
  final String userId;
  final ModuleId moduleId;

  /// Index opsi yang dipilih pengguna per pertanyaan (urutan sama dengan
  /// daftar pertanyaan statis modul). `null` = belum dijawab.
  final List<int?> answers;

  /// Skor akhir 0-100.
  final int score;

  /// Lulus jika skor >= ambang batas (lihat `SubmitQuizAttemptUseCase.passThreshold`).
  final bool passed;

  final DateTime? startedAt;
  final DateTime? completedAt;

  QuizAttemptEntity copyWith({
    String? id,
    String? userId,
    ModuleId? moduleId,
    List<int?>? answers,
    int? score,
    bool? passed,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return QuizAttemptEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      moduleId: moduleId ?? this.moduleId,
      answers: answers ?? this.answers,
      score: score ?? this.score,
      passed: passed ?? this.passed,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'moduleId': moduleId.name,
        'answers': answers,
        'score': score,
        'passed': passed,
        'startedAt': startedAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  /// Defensive fromJson with safe enum parsing and fallback values.
  factory QuizAttemptEntity.fromJson(Map<String, dynamic> json) {
    try {
      final moduleName = json['moduleId'] as String?;
      final moduleId = ModuleId.values.firstWhere(
        (e) => e.name == moduleName,
        orElse: () => ModuleId.whatIsEarthquake,
      );

      return QuizAttemptEntity(
        id: json['id'] as String? ?? '',
        userId: json['userId'] as String? ?? 'local_user',
        moduleId: moduleId,
        answers: List<int?>.from(json['answers'] as List? ?? []),
        score: json['score'] as int? ?? 0,
        passed: json['passed'] as bool? ?? false,
        startedAt: json['startedAt'] != null
            ? DateTime.tryParse(json['startedAt'] as String)
            : null,
        completedAt: json['completedAt'] != null
            ? DateTime.tryParse(json['completedAt'] as String)
            : null,
      );
    } catch (_) {
      return QuizAttemptEntity(
        id: json['id'] as String? ?? '',
        userId: json['userId'] as String? ?? 'local_user',
        moduleId: ModuleId.whatIsEarthquake,
      );
    }
  }

  @override
  List<Object?> get props => [id, userId, moduleId, score, passed];
}
