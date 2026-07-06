import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../learning/learning_provider.dart';
import '../shared/widgets/gempavox_menu_button.dart';
import '../shared/widgets/gempavox_scaffold.dart';
import 'home_provider.dart';

/// Beranda GEMPAVOX — 5 menu utama (Sitemap Level 1).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final progressAsync = ref.watch(learningProgressProvider);

    return profileAsync.when(
      data: (profile) {
        final name = profile?.name ?? '';

        return progressAsync.when(
          data: (progress) {
            final completedCount = progress.where((p) => p.isCompleted).length;
            final totalCount = 4; // 4 Modul mitigasi MVP

            final screenNarration = AppStrings.homeWithProgress(
              name,
              completedCount,
              totalCount,
            );

            return GempavoxScaffold(
              title: 'GEMPAVOX',
              screenNarration: screenNarration,
              showBackButton: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.screenPadH,
                  vertical: AppDimens.screenPadV,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Header Ringkas ─────────────────────────────────
                    _buildHeader(name, completedCount, totalCount),
                    const SizedBox(height: AppDimens.spaceLg),

                    // ── Menu Utama ─────────────────────────────────────
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        children: [
                          GempavoxMenuButton(
                            menuIndex: 1,
                            icon: Icons.menu_book_rounded,
                            label: 'Belajar Mitigasi',
                            subtitle: '4 Modul Kesiapsiagaan',
                            accentColor: AppColors.tertiary,
                            semanticsHint: 'Pelajari 4 modul kesiapsiagaan gempa',
                            onTap: () => context.push(AppRoutes.learning),
                          ),
                          GempavoxMenuButton(
                            menuIndex: 2,
                            icon: Icons.crisis_alert_rounded,
                            label: 'Simulasi Gempa',
                            subtitle: 'Level 1 & 2 Tersedia',
                            accentColor: AppColors.error,
                            semanticsHint: 'Latihan simulasi tindakan saat gempa',
                            onTap: () => context.push(AppRoutes.simulation),
                          ),
                          GempavoxMenuButton(
                            menuIndex: 3,
                            icon: Icons.bar_chart_rounded,
                            label: 'Hasil & Progress',
                            subtitle: 'Lihat pencapaian Anda',
                            accentColor: AppColors.secondary,
                            semanticsHint: 'Lihat hasil belajar dan progres simulasi',
                            onTap: () => context.push(AppRoutes.progress),
                          ),
                          GempavoxMenuButton(
                            menuIndex: 4,
                            icon: Icons.info_outline_rounded,
                            label: 'Pusat Informasi',
                            subtitle: 'Tips, kontak darurat & peta risiko',
                            accentColor: AppColors.tertiaryLight,
                            semanticsHint: 'Akses informasi gempa dan kontak darurat',
                            onTap: () => context.push(AppRoutes.infoCenter),
                          ),
                          GempavoxMenuButton(
                            menuIndex: 5,
                            icon: Icons.settings_accessibility_rounded,
                            label: 'Pengaturan',
                            subtitle: 'Aksesibilitas & preferensi audio',
                            accentColor: AppColors.textSecondary,
                            semanticsHint: 'Atur kecepatan suara dan preferensi aksesibilitas',
                            onTap: () => context.push(AppRoutes.settings),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const Scaffold(
            backgroundColor: AppColors.primary,
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (err, _) => _buildErrorScreen(err.toString()),
        );
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => _buildErrorScreen(err.toString()),
    );
  }

  Widget _buildErrorScreen(String message) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.spaceLg),
          child: Text(
            'Gagal memuat profil: $message',
            style: AppTextStyles.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String name, int completed, int total) {
    final progressPercent = total == 0 ? 0.0 : completed / total;

    return Semantics(
      label: 'Ringkasan progres belajar Anda. '
          '${name.isNotEmpty ? "Halo $name. " : ""}'
          'Anda menyelesaikan $completed dari $total modul.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Logo ringkas 48dp sesuai PRD v2
              ExcludeSemantics(
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    border: Border.all(color: AppColors.secondary, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.vibration_rounded,
                    size: 24,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Halo, Pengguna!' : 'Halo, $name!',
                      style: AppTextStyles.headlineMedium,
                    ),
                    Text(
                      'Siap Siaga Gempa dengan Suara',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spaceMd),
          // Progress summary bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Progres Belajar Mitigasi', style: AppTextStyles.bodySmall),
                  Text('$completed / $total Modul', style: AppTextStyles.labelMedium.copyWith(color: AppColors.secondary)),
                ],
              ),
              const SizedBox(height: AppDimens.spaceXxs),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusRound),
                child: LinearProgressIndicator(
                  value: progressPercent,
                  backgroundColor: AppColors.surface,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.tertiary),
                  minHeight: AppDimens.progressBarHeight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
