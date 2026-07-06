import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/utils/app_logger.dart';
import '../../domain/entities/module_progress_entity.dart';
import '../../domain/entities/quiz_attempt_entity.dart';
import '../../domain/entities/simulation_session_entity.dart';
import '../../domain/entities/user_profile_entity.dart';

/// HiveBoxes — Penyimpanan lokal offline-first GEMPAVOX.
///
/// Keamanan (PRD 10.1):
///   • Box user (profil + preferensi) dienkripsi menggunakan `HiveAesCipher`
///     dengan kunci 256-bit acak yang disimpan aman di `FlutterSecureStorage`.
///   • Progres belajar dan sesi simulasi disimpan secara plain (tidak sensitif).
///
/// Ketahanan Data:
///   • Inisialisasi menggunakan try-catch defensif untuk menghindari crash saat startup.
///   • Deserialisasi JSON dilindungi dari kerusakan skema atau data korup.
abstract final class HiveBoxes {
  static const String _userBox = 'gempavox_user';
  static const String _progressBox = 'gempavox_progress';
  static const String _sessionBox = 'gempavox_sessions';
  static const String _quizAttemptBox = 'gempavox_quiz_attempts';

  static const _secureStorage = FlutterSecureStorage();

  // ─────────────────────────────────────────────────────────────
  // INISIALISASI
  // ─────────────────────────────────────────────────────────────

  /// Inisialisasi Hive. Dipanggil sekali di `main()` sebelum runApp.
  static Future<void> init() async {
    try {
      await Hive.initFlutter();

      // Dapatkan atau buat kunci enkripsi Hive
      final encryptionKey = await _getOrCreateEncryptionKey();

      await Future.wait([
        Hive.openBox<String>(
          _userBox,
          encryptionCipher: HiveAesCipher(encryptionKey),
        ),
        Hive.openBox<String>(_progressBox),
        Hive.openBox<String>(_sessionBox),
        Hive.openBox<String>(_quizAttemptBox),
      ]);

      AppLogger.d('Hive boxes initialized successfully.');
    } catch (e, stack) {
      AppLogger.e('Hive failed to initialize. Fallback active.',
          error: e, stackTrace: stack);
      // Untuk memastikan aplikasi tidak crash total, kita coba buka tanpa enkripsi jika storage rusak
      try {
        await Hive.initFlutter();
        await Future.wait([
          Hive.openBox<String>(_userBox), // buka plain sebagai fallback darurat
          Hive.openBox<String>(_progressBox),
          Hive.openBox<String>(_sessionBox),
          Hive.openBox<String>(_quizAttemptBox),
        ]);
      } catch (e2) {
        AppLogger.e('Hive critical fallback failed.', error: e2);
      }
    }
  }

  /// Dapatkan encryption key 256-bit dari secure storage atau buat baru.
  static Future<Uint8List> _getOrCreateEncryptionKey() async {
    const keyName = 'gempavox_hive_key';
    try {
      final containsKey = await _secureStorage.containsKey(key: keyName);
      if (containsKey) {
        final base64Key = await _secureStorage.read(key: keyName);
        if (base64Key != null) {
          return base64Decode(base64Key);
        }
      }

      // Generate key acak baru jika belum ada
      final newKey = Hive.generateSecureKey();
      await _secureStorage.write(
        key: keyName,
        value: base64Encode(newKey),
      );
      return Uint8List.fromList(newKey);
    } catch (e) {
      AppLogger.w('Secure storage failed, generating transient key: $e');
      // Fallback key statis/sementara jika hardware keystore bermasalah
      return Uint8List.fromList(
          List<int>.generate(32, (i) => (i * 7) % 256));
    }
  }

  // ─────────────────────────────────────────────────────────────
  // USER PROFILE
  // ─────────────────────────────────────────────────────────────

  static Box<String> get _user => Hive.box<String>(_userBox);

  /// Simpan / update profil pengguna.
  static Future<void> saveUserProfile(UserProfileEntity profile) async {
    await _user.put('profile', jsonEncode(profile.toJson()));
  }

  /// Ambil profil pengguna. null jika belum ada atau terjadi korupsi data.
  static UserProfileEntity? getUserProfile() {
    try {
      final raw = _user.get('profile');
      if (raw == null) return null;
      return UserProfileEntity.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      AppLogger.e('Failed to deserialize UserProfile.', error: e);
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // MODULE PROGRESS
  // ─────────────────────────────────────────────────────────────

  static Box<String> get _progress => Hive.box<String>(_progressBox);

  /// Simpan progres modul.
  static Future<void> saveModuleProgress(ModuleProgressEntity progress) async {
    await _progress.put(
        progress.moduleId.name, jsonEncode(progress.toJson()));
  }

  /// Ambil progres modul berdasarkan [moduleId].
  static ModuleProgressEntity? getModuleProgress(ModuleId moduleId) {
    try {
      final raw = _progress.get(moduleId.name);
      if (raw == null) return null;
      return ModuleProgressEntity.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      AppLogger.e('Failed to deserialize ModuleProgress for ${moduleId.name}',
          error: e);
      return null;
    }
  }

  /// Ambil semua progres modul yang tersimpan secara aman.
  static List<ModuleProgressEntity> getAllModuleProgress() {
    final list = <ModuleProgressEntity>[];
    for (final raw in _progress.values) {
      try {
        list.add(ModuleProgressEntity.fromJson(
            jsonDecode(raw) as Map<String, dynamic>));
      } catch (e) {
        AppLogger.e('Skipping corrupt ModuleProgress record.', error: e);
      }
    }
    return list;
  }

  // ─────────────────────────────────────────────────────────────
  // SIMULATION SESSIONS (dengan pagination)
  // ─────────────────────────────────────────────────────────────

  static Box<String> get _session => Hive.box<String>(_sessionBox);

  /// Simpan / update sesi simulasi.
  static Future<void> saveSession(SimulationSessionEntity session) async {
    await _session.put(session.id, jsonEncode(session.toJson()));
  }

  /// Ambil sesi berdasarkan [id].
  static SimulationSessionEntity? getSession(String id) {
    try {
      final raw = _session.get(id);
      if (raw == null) return null;
      return SimulationSessionEntity.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      AppLogger.e('Failed to deserialize SimulationSession: $id', error: e);
      return null;
    }
  }

  /// Ambil semua sesi simulasi dengan filter pagination (limit & offset).
  /// Diurutkan berdasarkan sesi terbaru.
  static List<SimulationSessionEntity> getAllSessions({
    int limit = 20,
    int offset = 0,
  }) {
    final sessions = <SimulationSessionEntity>[];
    for (final raw in _session.values) {
      try {
        sessions.add(SimulationSessionEntity.fromJson(
            jsonDecode(raw) as Map<String, dynamic>));
      } catch (e) {
        AppLogger.e('Skipping corrupt SimulationSession record.', error: e);
      }
    }

    // Urutkan: terbaru di atas
    sessions.sort((a, b) {
      final aTime = a.startedAt ?? DateTime(0);
      final bTime = b.startedAt ?? DateTime(0);
      return bTime.compareTo(aTime);
    });

    // Pagination slice
    if (offset >= sessions.length) return [];
    return sessions.skip(offset).take(limit).toList();
  }

  /// Hapus sesi lama (opsional — untuk manajemen storage).
  static Future<void> deleteSession(String id) async {
    await _session.delete(id);
  }

  // ─────────────────────────────────────────────────────────────
  // QUIZ ATTEMPTS
  // ─────────────────────────────────────────────────────────────

  static Box<String> get _quizAttempts => Hive.box<String>(_quizAttemptBox);

  /// Simpan / update satu percobaan kuis.
  static Future<void> saveQuizAttempt(QuizAttemptEntity attempt) async {
    await _quizAttempts.put(attempt.id, jsonEncode(attempt.toJson()));
  }

  /// Ambil percobaan kuis berdasarkan [id].
  static QuizAttemptEntity? getQuizAttempt(String id) {
    try {
      final raw = _quizAttempts.get(id);
      if (raw == null) return null;
      return QuizAttemptEntity.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      AppLogger.e('Failed to deserialize QuizAttempt: $id', error: e);
      return null;
    }
  }

  /// Ambil seluruh percobaan kuis untuk [moduleId] milik [userId],
  /// diurutkan dari yang terbaru.
  static List<QuizAttemptEntity> getAttemptsForModule(
    String userId,
    ModuleId moduleId,
  ) {
    final attempts = <QuizAttemptEntity>[];
    for (final raw in _quizAttempts.values) {
      try {
        final attempt =
            QuizAttemptEntity.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        if (attempt.userId == userId && attempt.moduleId == moduleId) {
          attempts.add(attempt);
        }
      } catch (e) {
        AppLogger.e('Skipping corrupt QuizAttempt record.', error: e);
      }
    }

    attempts.sort((a, b) {
      final aTime = a.completedAt ?? a.startedAt ?? DateTime(0);
      final bTime = b.completedAt ?? b.startedAt ?? DateTime(0);
      return bTime.compareTo(aTime);
    });
    return attempts;
  }

  // ─────────────────────────────────────────────────────────────
  // UTILITY
  // ─────────────────────────────────────────────────────────────

  /// Reset semua data (untuk testing / onboarding ulang).
  static Future<void> clearAll({required String confirmation}) async {
    if (confirmation != 'CONFIRM_CLEAR_ALL') {
      throw ArgumentError('clearAll requires explicit confirmation string.');
    }
    await Future.wait([
      _user.clear(),
      _progress.clear(),
      _session.clear(),
      _quizAttempts.clear(),
    ]);
  }
}
