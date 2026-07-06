import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/simulation_session_entity.dart';

/// State simulasi — sealed class untuk seluruh lifecycle sesi.
sealed class SimulationState {
  const SimulationState();
}

final class SimulationIdle extends SimulationState {
  const SimulationIdle();
}

final class SimulationLoading extends SimulationState {
  const SimulationLoading();
}

final class SimulationConfirming extends SimulationState {
  const SimulationConfirming({required this.level});
  final SimulationLevel level;
}

final class SimulationInProgress extends SimulationState {
  const SimulationInProgress({
    required this.session,
    required this.currentNodeIndex,
    required this.isListeningForVoice,
    this.lastFeedback,
  });

  final SimulationSessionEntity session;
  final int currentNodeIndex;
  final bool isListeningForVoice;
  final String? lastFeedback;

  SimulationInProgress copyWith({
    SimulationSessionEntity? session,
    int? currentNodeIndex,
    bool? isListeningForVoice,
    String? lastFeedback,
  }) =>
      SimulationInProgress(
        session: session ?? this.session,
        currentNodeIndex: currentNodeIndex ?? this.currentNodeIndex,
        isListeningForVoice:
            isListeningForVoice ?? this.isListeningForVoice,
        lastFeedback: lastFeedback ?? this.lastFeedback,
      );
}

final class SimulationCompleted extends SimulationState {
  const SimulationCompleted({required this.session});
  final SimulationSessionEntity session;
}

final class SimulationError extends SimulationState {
  const SimulationError({required this.failure});
  final Failure failure;
}

/// StateNotifier untuk mengelola lifecycle sesi simulasi.
class SimulationNotifier extends StateNotifier<SimulationState> {
  SimulationNotifier(this._ref) : super(const SimulationIdle());

  final Ref _ref;

  /// Minta konfirmasi sebelum mulai simulasi.
  void requestConfirmation(SimulationLevel level) {
    state = SimulationConfirming(level: level);
  }

  /// Mulai sesi simulasi baru.
  Future<void> startSimulation(SimulationLevel level) async {
    state = const SimulationLoading();

    final useCase = _ref.read(startSimulationUseCaseProvider);
    final userId = _ref.read(currentUserIdProvider);
    final result = await useCase.call(userId: userId, level: level);

    state = result.fold(
      onSuccess: (session) => SimulationInProgress(
        session: session,
        currentNodeIndex: 0,
        isListeningForVoice: false,
      ),
      onFailure: (failure) => SimulationError(failure: failure as Failure),
    );
  }

  /// Catat keputusan pengguna.
  void recordDecision(String choiceId, bool isCorrect) {
    final current = state;
    if (current is! SimulationInProgress) return;

    final session = current.session;
    final updatedSession = session.copyWith(
      decisions: [...session.decisions, choiceId],
      correctDecisions:
          session.correctDecisions + (isCorrect ? 1 : 0),
      totalDecisions: session.totalDecisions + 1,
    );

    state = current.copyWith(
      session: updatedSession,
      currentNodeIndex: current.currentNodeIndex + 1,
    );
  }

  /// Selesaikan sesi simulasi.
  Future<void> completeSimulation(SimulationOutcome outcome) async {
    final current = state;
    if (current is! SimulationInProgress) return;

    final useCase = _ref.read(completeSimulationUseCaseProvider);
    final result = await useCase.call(
      sessionId: current.session.id,
      outcome: outcome,
      correctDecisions: current.session.correctDecisions,
      totalDecisions: current.session.totalDecisions,
      decisions: current.session.decisions,
    );

    state = result.fold(
      onSuccess: (session) => SimulationCompleted(session: session),
      onFailure: (failure) => SimulationError(failure: failure as Failure),
    );
  }

  /// Batalkan dan kembali ke idle.
  void cancel() {
    state = const SimulationIdle();
  }

  /// Reset ke idle.
  void reset() {
    state = const SimulationIdle();
  }
}

/// Provider untuk SimulationNotifier.
final simulationNotifierProvider =
    StateNotifierProvider.autoDispose<SimulationNotifier, SimulationState>(
  (ref) => SimulationNotifier(ref),
);

/// Provider untuk riwayat sesi (untuk ProgressScreen).
final simulationHistoryProvider =
    FutureProvider.autoDispose<List<SimulationSessionEntity>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repo = ref.watch(simulationRepositoryProvider);
  final result = await repo.getAllSessions(userId);
  return result.fold(
    onSuccess: (sessions) => sessions,
    onFailure: (failure) => throw failure as Object,
  );
});
