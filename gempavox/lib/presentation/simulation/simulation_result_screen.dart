import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/simulation_session_entity.dart';
import '../shared/widgets/error_state_widget.dart';
import '../shared/widgets/success_celebration_widget.dart';
import 'simulation_provider.dart';

/// SimulationResultScreen — Menampilkan hasil akhir kelulusan/kegagalan simulasi gempa.
class SimulationResultScreen extends ConsumerWidget {
  const SimulationResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simState = ref.watch(simulationNotifierProvider);

    // Keamanan: Jika layar ini diakses tanpa sesi aktif, redirect ke beranda
    if (simState is! SimulationCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(AppRoutes.home);
      });
      return const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final session = simState.session;
    final isSuccess = session.outcome == SimulationOutcome.success;

    final score = session.scorePercent;
    final outcomeLabel = isSuccess ? 'Berhasil Evakuasi' : 'Evakuasi Gagal';

    final narration = AppStrings.simulationResult(score, outcomeLabel);

    if (isSuccess) {
      return Scaffold(
        backgroundColor: AppColors.primary,
        body: SuccessCelebrationWidget(
          title: 'Selamat! Evakuasi Berhasil',
          message: 'Skor Kesiapsiagaan Anda: $score%\nSemua keputusan evakuasi Anda tepat.',
          narration: narration,
          onContinue: () {
            ref.read(simulationNotifierProvider.notifier).reset();
            // Refresh riwayat progres di progress screen
            ref.invalidate(simulationHistoryProvider);
            context.go(AppRoutes.simulation);
          },
        ),
      );
    } else {
      return Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ErrorStateWidget(
              title: 'Evakuasi Gagal',
              message: 'Skor Kesiapsiagaan Anda: $score%\nBeberapa keputusan Anda berisiko fatal saat gempa.',
              suggestion: 'Evaluasi keputusan Anda dan coba berlatih lagi di level ini.',
              narration: narration,
              onRetry: () {
                ref.read(simulationNotifierProvider.notifier).reset();
                ref.invalidate(simulationHistoryProvider);
                context.go(AppRoutes.simulation);
              },
            ),
          ),
        ),
      );
    }
  }
}
