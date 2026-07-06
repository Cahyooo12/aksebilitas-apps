import 'package:equatable/equatable.dart';

import 'lesson_step.dart';

/// ID modul Belajar Mitigasi (PRD 6.1 — 4 modul MVP).
enum ModuleId {
  /// Modul 1: Apa itu Gempa?
  whatIsEarthquake,

  /// Modul 2: Sebelum Gempa (Kesiapsiagaan)
  beforeEarthquake,

  /// Modul 3: Saat Gempa (Tindakan Darurat)
  duringEarthquake,

  /// Modul 4: Setelah Gempa (Pemulihan)
  afterEarthquake,
}

/// Status penyelesaian modul.
enum ModuleStatus {
  /// Belum dimulai
  notStarted,

  /// Sedang dikerjakan
  inProgress,

  /// Selesai (semua konten + kuis lulus)
  completed,
}

/// Entity progres modul Belajar Mitigasi.
///
/// Selaras dengan skema DB PRD 9.1 (tabel `module_progress`).
/// Satu record per [moduleId] per pengguna.
class ModuleProgressEntity extends Equatable {
  const ModuleProgressEntity({
    required this.moduleId,
    required this.userId,
    this.status = ModuleStatus.notStarted,
    this.completedSections = const [],
    this.quizScore,
    this.currentStep = LessonStep.explanation,
    this.lastQuizAttemptId,
    this.lastAccessedAt,
    this.completedAt,
  });

  final ModuleId moduleId;
  final String userId;
  final ModuleStatus status;

  /// Daftar ID section yang sudah didengarkan / selesai.
  final List<String> completedSections;

  /// Skor kuis (0–100). null jika belum mengerjakan kuis.
  final int? quizScore;

  /// Tahap lesson saat ini (explanation/miniChallenge/quiz/evaluation) —
  /// dipakai untuk resume modul persis di tempat pengguna terakhir berhenti.
  final LessonStep currentStep;

  /// ID [QuizAttemptEntity] terakhir, agar layar evaluasi bisa dibuka
  /// ulang setelah restart tanpa scan seluruh box percobaan kuis.
  final String? lastQuizAttemptId;

  final DateTime? lastAccessedAt;
  final DateTime? completedAt;

  bool get isCompleted => status == ModuleStatus.completed;
  bool get isInProgress => status == ModuleStatus.inProgress;

  ModuleProgressEntity copyWith({
    ModuleId? moduleId,
    String? userId,
    ModuleStatus? status,
    List<String>? completedSections,
    int? quizScore,
    LessonStep? currentStep,
    String? lastQuizAttemptId,
    DateTime? lastAccessedAt,
    DateTime? completedAt,
  }) {
    return ModuleProgressEntity(
      moduleId: moduleId ?? this.moduleId,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      completedSections: completedSections ?? this.completedSections,
      quizScore: quizScore ?? this.quizScore,
      currentStep: currentStep ?? this.currentStep,
      lastQuizAttemptId: lastQuizAttemptId ?? this.lastQuizAttemptId,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'moduleId': moduleId.name,
        'userId': userId,
        'status': status.name,
        'completedSections': completedSections,
        'quizScore': quizScore,
        'currentStep': currentStep.name,
        'lastQuizAttemptId': lastQuizAttemptId,
        'lastAccessedAt': lastAccessedAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  /// Defensive fromJson with safe enum parsing and fallback values.
  factory ModuleProgressEntity.fromJson(Map<String, dynamic> json) {
    try {
      final moduleName = json['moduleId'] as String?;
      final statusName = json['status'] as String?;

      final moduleId = ModuleId.values.firstWhere(
        (e) => e.name == moduleName,
        orElse: () => ModuleId.whatIsEarthquake,
      );

      final status = ModuleStatus.values.firstWhere(
        (e) => e.name == statusName,
        orElse: () => ModuleStatus.notStarted,
      );

      // Data lama (pra-Stage-1) tidak punya field ini — default ke explanation
      // agar modul lama tetap bisa dibuka dari awal tanpa crash.
      final stepName = json['currentStep'] as String?;
      final currentStep = LessonStep.values.firstWhere(
        (e) => e.name == stepName,
        orElse: () => LessonStep.explanation,
      );

      return ModuleProgressEntity(
        moduleId: moduleId,
        userId: json['userId'] as String? ?? 'local_user',
        status: status,
        completedSections: List<String>.from(
          json['completedSections'] as List? ?? [],
        ),
        quizScore: json['quizScore'] as int?,
        currentStep: currentStep,
        lastQuizAttemptId: json['lastQuizAttemptId'] as String?,
        lastAccessedAt: json['lastAccessedAt'] != null
            ? DateTime.tryParse(json['lastAccessedAt'] as String)
            : null,
        completedAt: json['completedAt'] != null
            ? DateTime.tryParse(json['completedAt'] as String)
            : null,
      );
    } catch (_) {
      return ModuleProgressEntity(
        moduleId: ModuleId.whatIsEarthquake,
        userId: json['userId'] as String? ?? 'local_user',
      );
    }
  }

  @override
  List<Object?> get props => [
        moduleId,
        userId,
        status,
        completedSections,
        quizScore,
        currentStep,
        lastQuizAttemptId,
      ];
}
