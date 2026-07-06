/// Result<T, F> — Monad untuk menangani sukses/gagal tanpa exception.
///
/// Digunakan di seluruh layer domain dan data GEMPAVOX sebagai
/// pengganti try/catch yang tersebar. Setiap use case dan repository
/// mengembalikan `Result<T, Failure>`.
///
/// Contoh penggunaan:
/// ```dart
/// final result = await repository.getProgress(userId, moduleId);
/// result.fold(
///   onSuccess: (data) => // gunakan data,
///   onFailure: (failure) => // tangani error,
/// );
/// ```
library;

import '../error/failures.dart';

/// Sealed class yang merepresentasikan hasil operasi yang bisa sukses atau gagal.
sealed class Result<T> {
  const Result();

  /// Buat Result sukses dengan nilai [value].
  factory Result.success(T value) = _Success<T>;

  /// Buat Result gagal dengan [failure].
  factory Result.failure(Failure failure) = _Failure<T>;

  // ─────────────────────────────────────────────────────────────
  // QUERY PROPERTIES
  // ─────────────────────────────────────────────────────────────

  bool get isSuccess => this is _Success<T>;
  bool get isFailure => this is _Failure<T>;

  T? get valueOrNull => switch (this) {
        _Success(:final value) => value,
        _Failure() => null,
      };

  Failure? get failureOrNull => switch (this) {
        _Success() => null,
        _Failure(:final failure) => failure,
      };

  T get requireValue {
    return switch (this) {
      _Success(:final value) => value,
      _Failure(:final failure) =>
        throw StateError('Result.requireValue called on failure: ${failure.message}'),
    };
  }

  // ─────────────────────────────────────────────────────────────
  // TRANSFORMERS
  // ─────────────────────────────────────────────────────────────

  /// Fold ke nilai [R] berdasarkan sukses atau gagal.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      _Success(:final value) => onSuccess(value),
      _Failure(:final failure) => onFailure(failure),
    };
  }

  /// Transform nilai jika sukses; biarkan failure apa adanya.
  Result<R> map<R>(R Function(T value) transform) {
    return switch (this) {
      _Success(:final value) => Result.success(transform(value)),
      _Failure(:final failure) => Result.failure(failure),
    };
  }

  /// Chain operasi yang juga mengembalikan Result.
  Future<Result<R>> flatMapAsync<R>(
    Future<Result<R>> Function(T value) transform,
  ) async {
    return switch (this) {
      _Success(:final value) => await transform(value),
      _Failure(:final failure) => Result.failure(failure),
    };
  }
}

final class _Success<T> extends Result<T> {
  const _Success(this.value);
  final T value;
}

final class _Failure<T> extends Result<T> {
  const _Failure(this.failure);
  final Failure failure;
}
