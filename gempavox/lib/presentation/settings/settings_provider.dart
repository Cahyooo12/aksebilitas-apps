import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/tts_service.dart';
import '../../core/di/providers.dart';
import '../../core/utils/uuid_generator.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../home/home_provider.dart';

/// Provider state untuk tema (high contrast toggle).
///
/// Nilai awal berupa fallback (dark mode); nilai sebenarnya disinkronkan
/// dari [UserProfileEntity.isHighContrast] tersimpan setelah
/// [SettingsNotifier._loadSettings] selesai memuat profil.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

class SettingsNotifier extends StateNotifier<AsyncValue<UserProfileEntity>> {
  SettingsNotifier(this._ref) : super(const AsyncValue.loading()) {
    _loadSettings();
  }

  final Ref _ref;

  Future<void> _loadSettings() async {
    final repo = _ref.read(userRepositoryProvider);
    final result = await repo.getProfile();

    state = result.fold(
      onSuccess: (profile) {
        final data = profile ??
            UserProfileEntity(
              id: UuidGenerator.generateLocalUserId(),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );
        _ref.read(themeModeProvider.notifier).state =
            data.isHighContrast ? ThemeMode.dark : ThemeMode.light;
        return AsyncValue.data(data);
      },
      onFailure: (failure) => AsyncValue.error(failure as Object, StackTrace.current),
    );
  }

  Future<void> updateTtsRate(double rate) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(ttsRate: rate, updatedAt: DateTime.now());
    state = AsyncValue.data(updated);

    final repo = _ref.read(userRepositoryProvider);
    await repo.saveProfile(updated);
    _ref.read(ttsServiceProvider).setRate(rate);
  }

  Future<void> updateTtsPitch(double pitch) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(ttsPitch: pitch, updatedAt: DateTime.now());
    state = AsyncValue.data(updated);

    final repo = _ref.read(userRepositoryProvider);
    await repo.saveProfile(updated);
    _ref.read(ttsServiceProvider).setPitch(pitch);
  }

  Future<void> updateTtsVolume(double volume) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(ttsVolume: volume, updatedAt: DateTime.now());
    state = AsyncValue.data(updated);

    final repo = _ref.read(userRepositoryProvider);
    await repo.saveProfile(updated);
    _ref.read(ttsServiceProvider).setVolume(volume);
  }

  Future<void> toggleHighContrast(bool val) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(isHighContrast: val, updatedAt: DateTime.now());
    state = AsyncValue.data(updated);

    final repo = _ref.read(userRepositoryProvider);
    await repo.saveProfile(updated);

    // Update global theme state
    _ref.read(themeModeProvider.notifier).state =
        val ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> resetOnboarding() async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(onboardingDone: false, updatedAt: DateTime.now());
    state = AsyncValue.data(updated);

    final repo = _ref.read(userRepositoryProvider);
    await repo.saveProfile(updated);
    
    // Refresh profil di home
    _ref.invalidate(userProfileProvider);
  }
}

final settingsNotifierProvider = StateNotifierProvider.autoDispose<
    SettingsNotifier, AsyncValue<UserProfileEntity>>((ref) {
  return SettingsNotifier(ref);
});
