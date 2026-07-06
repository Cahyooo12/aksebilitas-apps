import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/module_progress_entity.dart';
import '../../domain/entities/simulation_session_entity.dart';
import '../shared/widgets/empty_state_widget.dart';
import '../shared/widgets/error_state_widget.dart';
import '../shared/widgets/gempavox_scaffold.dart';
import '../shared/widgets/loading_shimmer_widget.dart';
import '../learning/learning_provider.dart';
import '../simulation/simulation_provider.dart';

/// ProgressScreen — Hasil & Progres pengguna nyata.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(learningProgressProvider);
    final historyAsync = ref.watch(simulationHistoryProvider);

    return GempavoxScaffold(
      title: 'Hasil & Progress',
      screenNarration: AppStrings.progressNarration,
      child: progressAsync.when(
        data: (modules) {
          return historyAsync.when(
            data: (sessions) {
              final completedModules = modules.where((m) => m.isCompleted).length;
              final completedSessions = sessions.where((s) => s.isCompleted).length;
              final avgScore = sessions.isEmpty
                  ? 0
                  : sessions.map((s) => s.scorePercent).reduce((a, b) => a + b) ~/
                      sessions.length;

              // Update narasi dengan data statistik riil
              final summaryNarration = AppStrings.progressSummary(
                completedModules,
                completedSessions,
                avgScore,
              );

              return ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.screenPadH,
                  vertical: AppDimens.screenPadV,
                ),
                children: [
                  // ── Ringkasan Stats (2 kolom + full width) ──────────
                  Semantics(
                    label: summaryNarration,
                    child: _buildSummaryCards(completedModules, modules.length, completedSessions, avgScore, sessions.isEmpty),
                  ),
                  const SizedBox(height: AppDimens.spaceLg),

                  // ── Progres Modul ────────────────────────────────────
                  Text('Modul Belajar', style: AppTextStyles.headlineMedium),
                  const SizedBox(height: AppDimens.spaceMd),
                  ...modules.map((p) => _ModuleProgressTile(progress: p)),
                  const SizedBox(height: AppDimens.spaceLg),

                  // ── Riwayat Simulasi ─────────────────────────────────
                  Text('Riwayat Simulasi', style: AppTextStyles.headlineMedium),
                  const SizedBox(height: AppDimens.spaceMd),
                  if (sessions.isEmpty)
                    EmptyStateWidget(
                      icon: Icons.history_rounded,
                      title: 'Belum Ada Riwayat',
                      message: 'Mulai latihan pertama Anda di menu Simulasi Gempa.',
                      narration: AppStrings.emptySimulations,
                    )
                  else
                    ...sessions.map((s) => _SessionHistoryTile(session: s)),
                  const SizedBox(height: AppDimens.spaceXl),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(AppDimens.screenPadH),
              child: LoadingShimmerWidget(),
            ),
            error: (err, stack) => _buildError(ref, err.toString()),
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.all(AppDimens.screenPadH),
          child: LoadingShimmerWidget(),
        ),
        error: (err, stack) => _buildError(ref, err.toString()),
      ),
    );
  }

  Widget _buildError(WidgetRef ref, String message) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.screenPadH),
      child: ErrorStateWidget(
        title: 'Gagal Memuat Progres',
        message: message,
        suggestion: 'Pastikan memori penyimpanan tidak penuh.',
        narration: 'Gagal memuat progres belajar dan simulasi.',
        onRetry: () {
          ref.refresh(learningProgressProvider);
          ref.refresh(simulationHistoryProvider);
        },
      ),
    );
  }

  Widget _buildSummaryCards(
    int completedModules,
    int totalModules,
    int completedSessions,
    int avgScore,
    bool isSessionsEmpty,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Modul Selesai',
                value: '$completedModules / $totalModules',
                icon: Icons.menu_book_rounded,
                color: AppColors.tertiary,
              ),
            ),
            const SizedBox(width: AppDimens.spaceSm),
            Expanded(
              child: _StatCard(
                label: 'Simulasi Selesai',
                value: '$completedSessions',
                icon: Icons.crisis_alert_rounded,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.spaceSm),
        _StatCard(
          label: 'Rata-rata Skor Simulasi',
          value: isSessionsEmpty ? '-' : '$avgScore%',
          icon: Icons.bar_chart_rounded,
          color: AppColors.secondary,
          isFullWidth: true,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.isFullWidth = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.all(AppDimens.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Icon(icon, size: AppDimens.iconMd, color: color),
            const SizedBox(height: AppDimens.spaceXs),
            Text(value, style: AppTextStyles.headlineLarge.copyWith(color: color)),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _ModuleProgressTile extends StatelessWidget {
  const _ModuleProgressTile({required this.progress});
  final ModuleProgressEntity progress;

  String get _moduleName => switch (progress.moduleId) {
        ModuleId.whatIsEarthquake => 'Apa itu Gempa?',
        ModuleId.beforeEarthquake => 'Sebelum Gempa',
        ModuleId.duringEarthquake => 'Saat Gempa',
        ModuleId.afterEarthquake => 'Setelah Gempa',
      };

  Color get _statusColor => switch (progress.status) {
        ModuleStatus.completed => AppColors.success,
        ModuleStatus.inProgress => AppColors.secondary,
        ModuleStatus.notStarted => AppColors.textDisabled,
      };

  double get _progressValue {
    if (progress.status == ModuleStatus.completed) return 1.0;
    if (progress.status == ModuleStatus.notStarted) return 0.0;
    // inProgress: 1 section = 20% progress (anggap 5 sections per modul)
    final sectionsCount = progress.completedSections.length;
    return (sectionsCount * 0.2).clamp(0.1, 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spaceSm),
      child: Semantics(
        label: 'Modul $_moduleName: ${progress.status.name}. '
            'Progres: ${(_progressValue * 100).round()}%',
        child: Container(
          padding: const EdgeInsets.all(AppDimens.spaceMd),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(_moduleName, style: AppTextStyles.titleMedium),
                  ),
                  Text(
                    '${(_progressValue * 100).round()}%',
                    style: AppTextStyles.labelLarge.copyWith(color: _statusColor),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spaceSm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusRound),
                child: LinearProgressIndicator(
                  value: _progressValue,
                  backgroundColor: AppColors.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(_statusColor),
                  minHeight: AppDimens.progressBarHeight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionHistoryTile extends StatelessWidget {
  const _SessionHistoryTile({required this.session});
  final SimulationSessionEntity session;

  String get _levelName => switch (session.level) {
        SimulationLevel.level1 => 'Level 1: Dalam Ruangan',
        SimulationLevel.level2 => 'Level 2: Luar Ruangan',
        SimulationLevel.level3 => 'Level 3: Gempa + Kebakaran',
        SimulationLevel.level4 => 'Level 4: Lokasi Publik',
        SimulationLevel.level5 => 'Level 5: Gempa + Tsunami',
      };

  Color get _outcomeColor => switch (session.outcome) {
        SimulationOutcome.success => AppColors.success,
        SimulationOutcome.failed => AppColors.error,
        SimulationOutcome.abandoned => AppColors.textDisabled,
        null => AppColors.secondary,
      };

  String get _outcomeLabel => switch (session.outcome) {
        SimulationOutcome.success => 'Berhasil',
        SimulationOutcome.failed => 'Gagal',
        SimulationOutcome.abandoned => 'Tidak Selesai',
        null => 'Berjalan',
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spaceSm),
      child: Semantics(
        label: 'Sesi $_levelName. Hasil: $_outcomeLabel. Skor: ${session.scorePercent}%.',
        child: Container(
          padding: const EdgeInsets.all(AppDimens.spaceMd),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(
              color: _outcomeColor.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_levelName, style: AppTextStyles.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      session.startedAt != null ? _formatDate(session.startedAt!) : '-',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${session.scorePercent}%',
                    style: AppTextStyles.headlineMedium.copyWith(color: _outcomeColor),
                  ),
                  Text(
                    _outcomeLabel,
                    style: AppTextStyles.caption.copyWith(color: _outcomeColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
