import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/tts_service.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/module_progress_entity.dart';
import '../shared/widgets/error_state_widget.dart';
import '../shared/widgets/gempavox_scaffold.dart';
import '../shared/widgets/loading_shimmer_widget.dart';
import 'learning_provider.dart';

/// Data display untuk tiap modul belajar.
class _ModuleInfo {
  const _ModuleInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.durationMin,
  });
  final ModuleId id;
  final String title;
  final String subtitle;
  final IconData icon;
  final int durationMin;
}

const _modules = [
  _ModuleInfo(
    id: ModuleId.whatIsEarthquake,
    title: 'Apa itu Gempa?',
    subtitle: 'Penyebab, jenis, dan skala gempa bumi',
    icon: Icons.public_rounded,
    durationMin: 8,
  ),
  _ModuleInfo(
    id: ModuleId.beforeEarthquake,
    title: 'Sebelum Gempa',
    subtitle: 'Kesiapsiagaan dan persiapan rumah',
    icon: Icons.home_repair_service_rounded,
    durationMin: 10,
  ),
  _ModuleInfo(
    id: ModuleId.duringEarthquake,
    title: 'Saat Gempa',
    subtitle: 'Tindakan darurat yang tepat & cepat',
    icon: Icons.warning_amber_rounded,
    durationMin: 12,
  ),
  _ModuleInfo(
    id: ModuleId.afterEarthquake,
    title: 'Setelah Gempa',
    subtitle: 'Evaluasi keamanan dan pemulihan',
    icon: Icons.healing_rounded,
    durationMin: 9,
  ),
];

/// LearningScreen — Belajar Mitigasi (4 Modul).
class LearningScreen extends ConsumerWidget {
  const LearningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(learningProgressProvider);

    return GempavoxScaffold(
      title: 'Belajar Mitigasi',
      screenNarration: AppStrings.learningNarration,
      child: progressAsync.when(
        data: (progressList) {
          final completedModules = progressList.where((p) => p.isCompleted).length;
          final totalPercent = progressList.isEmpty ? 0.0 : completedModules / _modules.length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Global Progress Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadH,
                  AppDimens.spaceMd,
                  AppDimens.screenPadH,
                  0,
                ),
                child: Semantics(
                  label: 'Progres belajar global Anda. $completedModules dari ${_modules.length} modul selesai.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Selesai Belajar', style: AppTextStyles.bodySmall),
                          Text('${(totalPercent * 100).round()}%',
                              style: AppTextStyles.labelMedium.copyWith(color: AppColors.tertiary)),
                        ],
                      ),
                      const SizedBox(height: AppDimens.spaceXxs),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppDimens.radiusRound),
                        child: LinearProgressIndicator(
                          value: totalPercent,
                          backgroundColor: AppColors.surface,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.tertiary),
                          minHeight: AppDimens.progressBarHeight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Module List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.screenPadH,
                    vertical: AppDimens.screenPadV,
                  ),
                  itemCount: _modules.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppDimens.spaceSm),
                  itemBuilder: (context, index) {
                    final module = _modules[index];
                    final isUnlocked = isModuleUnlocked(progressList, module.id);
                    final status = getModuleStatus(progressList, module.id);

                    return _ModuleCard(
                      module: module,
                      index: index + 1,
                      isUnlocked: isUnlocked,
                      status: status,
                      onTap: () => _handleModuleTap(context, ref, module, isUnlocked, index),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.all(AppDimens.screenPadH),
          child: LoadingShimmerWidget(),
        ),
        error: (err, stack) => Padding(
          padding: const EdgeInsets.all(AppDimens.screenPadH),
          child: ErrorStateWidget(
            title: 'Kesalahan Memuat Data',
            message: err.toString(),
            suggestion: 'Tutup dan buka kembali aplikasi atau periksa memori perangkat.',
            narration: 'Terjadi kesalahan saat memuat progres belajar.',
            onRetry: () => ref.refresh(learningProgressProvider),
          ),
        ),
      ),
    );
  }

  void _handleModuleTap(
    BuildContext context,
    WidgetRef ref,
    _ModuleInfo module,
    bool isUnlocked,
    int index,
  ) {
    final tts = ref.read(ttsServiceProvider);
    if (!isUnlocked) {
      HapticFeedback.heavyImpact();
      final prerequisiteName = _modules[index - 1].title;
      tts.speak(AppStrings.moduleLockedNarration(module.title, prerequisiteName));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Selesaikan modul "$prerequisiteName" terlebih dahulu.',
            style: const TextStyle(color: AppColors.textOnError),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();
    tts.speak('Memilih modul ${module.title}. Konten audio akan segera diputar.');
    context.push('${AppRoutes.learning}/${module.id.name}');
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.index,
    required this.isUnlocked,
    required this.status,
    required this.onTap,
  });

  final _ModuleInfo module;
  final int index;
  final bool isUnlocked;
  final ModuleStatus status;
  final VoidCallback onTap;

  Color get _statusColor {
    return switch (status) {
      ModuleStatus.completed => AppColors.success,
      ModuleStatus.inProgress => AppColors.secondary,
      ModuleStatus.notStarted => isUnlocked ? AppColors.tertiary : AppColors.textDisabled,
    };
  }

  String get _statusLabel {
    return switch (status) {
      ModuleStatus.completed => 'Selesai',
      ModuleStatus.inProgress => 'Sedang Dipelajari',
      ModuleStatus.notStarted => isUnlocked ? 'Mulai Belajar' : 'Terkunci',
    };
  }

  IconData get _statusIcon {
    return switch (status) {
      ModuleStatus.completed => Icons.check_circle_rounded,
      ModuleStatus.inProgress => Icons.play_circle_rounded,
      ModuleStatus.notStarted => isUnlocked ? Icons.radio_button_unchecked_rounded : Icons.lock_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Modul $index: ${module.title}. $_statusLabel. Durasi ${module.durationMin} menit.',
      hint: isUnlocked ? 'Ketuk dua kali untuk membuka modul' : 'Modul terkunci',
      enabled: isUnlocked,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          child: Ink(
            padding: const EdgeInsets.all(AppDimens.spaceMd),
            decoration: BoxDecoration(
              color: isUnlocked ? AppColors.surface : AppColors.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
              border: Border.all(
                color: _statusColor.withValues(alpha: isUnlocked ? 0.5 : 0.2),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                // ── Nomor + Ikon (dekoratif) ────────────────────
                ExcludeSemantics(child: _buildIconArea()),
                const SizedBox(width: AppDimens.spaceMd),

                // ── Teks ────────────────────────────────────────
                Expanded(child: _buildTextArea()),

                // ── Status + Durasi (dekoratif) ─────────────────
                ExcludeSemantics(child: _buildStatusArea()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconArea() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
          child: Icon(module.icon, size: 28, color: _statusColor),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(
            color: AppColors.primaryDark,
            borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            border: Border.all(color: _statusColor, width: 1),
          ),
          child: Text(
            '$index',
            style: AppTextStyles.labelMedium.copyWith(color: _statusColor),
          ),
        ),
      ],
    );
  }

  Widget _buildTextArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          module.title,
          style: AppTextStyles.headlineSmall.copyWith(
            color: isUnlocked ? AppColors.textPrimary : AppColors.textDisabled,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          module.subtitle,
          style: AppTextStyles.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildStatusArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Icon(_statusIcon, size: AppDimens.iconSm + 4, color: _statusColor),
        const SizedBox(height: 4),
        Text(
          '${module.durationMin} mnt',
          style: AppTextStyles.caption.copyWith(color: _statusColor),
        ),
      ],
    );
  }
}
