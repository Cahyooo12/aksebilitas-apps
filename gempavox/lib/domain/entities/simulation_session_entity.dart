import 'package:equatable/equatable.dart';

/// Level Simulasi Gempa (PRD 6.1 — 5 level, MVP aktif: 1 & 2).
enum SimulationLevel {
  /// Level 1: Gempa saat di dalam ruangan — skenario dasar
  level1,

  /// Level 2: Gempa saat di luar ruangan — skenario menengah
  level2,

  /// Level 3: Gempa diikuti kebakaran (V2)
  level3,

  /// Level 4: Gempa di lokasi publik (V2)
  level4,

  /// Level 5: Gempa + tsunami (V2)
  level5,
}

/// Level yang aktif di MVP.
const Set<SimulationLevel> activeMvpLevels = {
  SimulationLevel.level1,
  SimulationLevel.level2,
};

/// Hasil akhir sesi simulasi.
enum SimulationOutcome {
  /// Berhasil — semua keputusan tepat
  success,

  /// Gagal — ada keputusan fatal yang salah
  failed,

  /// Tidak selesai — pengguna keluar di tengah sesi
  abandoned,
}

/// Entity sesi simulasi gempa.
///
/// Selaras dengan skema DB PRD 9.1 (tabel `simulation_sessions`).
/// Satu record per sesi yang dimulai pengguna.
class SimulationSessionEntity extends Equatable {
  const SimulationSessionEntity({
    required this.id,
    required this.userId,
    required this.level,
    this.outcome,
    this.decisions = const [],
    this.correctDecisions = 0,
    this.totalDecisions = 0,
    this.durationSeconds = 0,
    this.startedAt,
    this.endedAt,
  });

  final String id;
  final String userId;
  final SimulationLevel level;

  /// Outcome sesi. null jika sesi masih berjalan.
  final SimulationOutcome? outcome;

  /// Riwayat keputusan yang diambil pengguna (ID node scenario).
  final List<String> decisions;

  final int correctDecisions;
  final int totalDecisions;

  /// Durasi sesi dalam detik.
  final int durationSeconds;

  final DateTime? startedAt;
  final DateTime? endedAt;

  bool get isCompleted => outcome != null;
  int get scorePercent => totalDecisions == 0
      ? 0
      : ((correctDecisions / totalDecisions) * 100).round();

  SimulationSessionEntity copyWith({
    String? id,
    String? userId,
    SimulationLevel? level,
    SimulationOutcome? outcome,
    List<String>? decisions,
    int? correctDecisions,
    int? totalDecisions,
    int? durationSeconds,
    DateTime? startedAt,
    DateTime? endedAt,
  }) {
    return SimulationSessionEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      level: level ?? this.level,
      outcome: outcome ?? this.outcome,
      decisions: decisions ?? this.decisions,
      correctDecisions: correctDecisions ?? this.correctDecisions,
      totalDecisions: totalDecisions ?? this.totalDecisions,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'level': level.name,
        'outcome': outcome?.name,
        'decisions': decisions,
        'correctDecisions': correctDecisions,
        'totalDecisions': totalDecisions,
        'durationSeconds': durationSeconds,
        'startedAt': startedAt?.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
      };

  /// Defensive fromJson with safe enum parsing and fallbacks.
  factory SimulationSessionEntity.fromJson(Map<String, dynamic> json) {
    try {
      final levelName = json['level'] as String?;
      final outcomeName = json['outcome'] as String?;

      final level = SimulationLevel.values.firstWhere(
        (e) => e.name == levelName,
        orElse: () => SimulationLevel.level1,
      );

      final SimulationOutcome? outcome = outcomeName != null
          ? SimulationOutcome.values.firstWhere(
              (e) => e.name == outcomeName,
              orElse: () => SimulationOutcome.abandoned,
            )
          : null;

      return SimulationSessionEntity(
        id: json['id'] as String? ?? '',
        userId: json['userId'] as String? ?? 'local_user',
        level: level,
        outcome: outcome,
        decisions: List<String>.from(json['decisions'] as List? ?? []),
        correctDecisions: json['correctDecisions'] as int? ?? 0,
        totalDecisions: json['totalDecisions'] as int? ?? 0,
        durationSeconds: json['durationSeconds'] as int? ?? 0,
        startedAt: json['startedAt'] != null
            ? DateTime.tryParse(json['startedAt'] as String)
            : null,
        endedAt: json['endedAt'] != null
            ? DateTime.tryParse(json['endedAt'] as String)
            : null,
      );
    } catch (_) {
      return SimulationSessionEntity(
        id: json['id'] as String? ?? '',
        userId: json['userId'] as String? ?? 'local_user',
        level: SimulationLevel.level1,
        outcome: SimulationOutcome.abandoned,
      );
    }
  }

  @override
  List<Object?> get props => [id, userId, level, outcome, scorePercent];
}
