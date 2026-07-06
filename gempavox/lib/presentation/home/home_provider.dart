import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/entities/user_profile_entity.dart';

/// Provider status profil pengguna.
final userProfileProvider =
    FutureProvider.autoDispose<UserProfileEntity?>((ref) async {
  final repo = ref.watch(userRepositoryProvider);
  final result = await repo.getProfile();
  return result.fold(
    onSuccess: (profile) => profile,
    onFailure: (failure) => null,
  );
});
