import 'package:equatable/equatable.dart';
import '../../core/utils/uuid_generator.dart';

/// Entity profil pengguna GEMPAVOX.
///
/// Selaras dengan skema DB PRD 9.1 (tabel `user_profiles`).
/// Disimpan via HiveBoxes sebagai JSON.
///
/// Field minimal untuk MVP:
///   [id]              — UUID, key unik
///   [name]            — nama panggilan (opsional, untuk personalisasi narasi)
///   [ttsRate]         — kecepatan TTS pilihan pengguna (0.1–1.0)
///   [ttsPitch]        — nada TTS (0.5–2.0)
///   [isHighContrast]  — mode kontras tinggi
///   [onboardingDone]  — apakah tutorial pertama kali sudah selesai
class UserProfileEntity extends Equatable {
  const UserProfileEntity({
    required this.id,
    this.name = '',
    this.ttsRate = 0.5,
    this.ttsPitch = 1.0,
    this.ttsVolume = 1.0,
    this.isHighContrast = false,
    this.onboardingDone = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final double ttsRate;
  final double ttsPitch;
  final double ttsVolume;
  final bool isHighContrast;
  final bool onboardingDone;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfileEntity copyWith({
    String? id,
    String? name,
    double? ttsRate,
    double? ttsPitch,
    double? ttsVolume,
    bool? isHighContrast,
    bool? onboardingDone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfileEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      ttsRate: ttsRate ?? this.ttsRate,
      ttsPitch: ttsPitch ?? this.ttsPitch,
      ttsVolume: ttsVolume ?? this.ttsVolume,
      isHighContrast: isHighContrast ?? this.isHighContrast,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ttsRate': ttsRate,
        'ttsPitch': ttsPitch,
        'ttsVolume': ttsVolume,
        'isHighContrast': isHighContrast,
        'onboardingDone': onboardingDone,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  /// Defensive fromJson with safe parsing and try-catch fallback.
  factory UserProfileEntity.fromJson(Map<String, dynamic> json) {
    try {
      return UserProfileEntity(
        id: json['id'] as String? ?? UuidGenerator.generate(),
        name: json['name'] as String? ?? '',
        ttsRate: (json['ttsRate'] as num?)?.toDouble().clamp(0.1, 1.0) ?? 0.5,
        ttsPitch: (json['ttsPitch'] as num?)?.toDouble().clamp(0.5, 2.0) ?? 1.0,
        ttsVolume: (json['ttsVolume'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 1.0,
        isHighContrast: json['isHighContrast'] as bool? ?? false,
        onboardingDone: json['onboardingDone'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'] as String)
            : null,
      );
    } catch (_) {
      // Return default safe profile on error to prevent crashes
      return UserProfileEntity(
        id: UuidGenerator.generate(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  List<Object?> get props => [
        id,
        name,
        ttsRate,
        ttsPitch,
        ttsVolume,
        isHighContrast,
        onboardingDone,
      ];
}
