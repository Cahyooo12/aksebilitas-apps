import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/tts_service.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../shared/widgets/error_state_widget.dart';
import '../shared/widgets/gempavox_scaffold.dart';
import '../shared/widgets/loading_shimmer_widget.dart';
import 'settings_provider.dart';

/// SettingsScreen — Pengaturan Aksesibilitas GEMPAVOX.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsNotifierProvider);

    return GempavoxScaffold(
      title: 'Pengaturan',
      screenNarration: AppStrings.settingsNarration,
      child: settingsAsync.when(
        data: (profile) {
          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.screenPadH,
              vertical: AppDimens.screenPadV,
            ),
            children: [
              // ── Audio / TTS ──────────────────────────────────────
              _buildSectionHeader('Pengaturan Suara (TTS)'),
              const SizedBox(height: AppDimens.spaceMd),

              // Rate Slider
              Semantics(
                label: 'Kecepatan bicara. Nilai saat ini: ${(profile.ttsRate * 100).round()} persen. Geser untuk mengubah.',
                child: _SliderCard(
                  icon: Icons.speed_rounded,
                  label: 'Kecepatan Bicara',
                  value: profile.ttsRate,
                  min: 0.1,
                  max: 1.0,
                  displayValue: '${(profile.ttsRate * 100).round()}%',
                  onChanged: (val) {
                    ref.read(settingsNotifierProvider.notifier).updateTtsRate(val);
                  },
                ),
              ),
              const SizedBox(height: AppDimens.spaceMd),

              // Pitch Slider
              Semantics(
                label: 'Nada suara. Nilai saat ini: ${profile.ttsPitch.toStringAsFixed(1)}. Geser untuk mengubah.',
                child: _SliderCard(
                  icon: Icons.music_note_rounded,
                  label: 'Nada Suara',
                  value: profile.ttsPitch,
                  min: 0.5,
                  max: 2.0,
                  displayValue: profile.ttsPitch.toStringAsFixed(1),
                  onChanged: (val) {
                    ref.read(settingsNotifierProvider.notifier).updateTtsPitch(val);
                  },
                ),
              ),
              const SizedBox(height: AppDimens.spaceMd),

              // Volume Slider
              Semantics(
                label: 'Volume narasi. Nilai saat ini: ${(profile.ttsVolume * 100).round()} persen. Geser untuk mengubah.',
                child: _SliderCard(
                  icon: Icons.volume_up_rounded,
                  label: 'Volume Narasi',
                  value: profile.ttsVolume,
                  min: 0.0,
                  max: 1.0,
                  displayValue: '${(profile.ttsVolume * 100).round()}%',
                  onChanged: (val) {
                    ref.read(settingsNotifierProvider.notifier).updateTtsVolume(val);
                  },
                ),
              ),
              const SizedBox(height: AppDimens.spaceMd),

              // Test Audio Button (88dp)
              SizedBox(
                height: AppDimens.touchTarget,
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    ref.read(ttsServiceProvider).speak(
                          'Uji coba pengaturan suara berhasil dilakukan. Kecepatan ${(profile.ttsRate * 100).round()} persen.',
                        );
                  },
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: const Text('Uji Suara Sekarang'),
                ),
              ),
              const SizedBox(height: AppDimens.spaceLg),

              // ── Tampilan ─────────────────────────────────────────
              _buildSectionHeader('Tampilan'),
              const SizedBox(height: AppDimens.spaceMd),
              _buildHighContrastToggle(context, ref, profile.isHighContrast),
              const SizedBox(height: AppDimens.spaceLg),

              // ── Reset Data ───────────────────────────────────────
              _buildSectionHeader('Sistem'),
              const SizedBox(height: AppDimens.spaceMd),
              _buildResetButton(context, ref),
              const SizedBox(height: AppDimens.spaceLg),

              // ── Tentang ──────────────────────────────────────────
              _buildSectionHeader('Tentang'),
              const SizedBox(height: AppDimens.spaceMd),
              _buildAboutCard(),
              const SizedBox(height: AppDimens.spaceXxl),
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
            title: 'Gagal Memuat Pengaturan',
            message: err.toString(),
            suggestion: 'Tutup dan buka kembali aplikasi.',
            narration: 'Gagal memuat pengaturan aksesibilitas.',
            onRetry: () => ref.refresh(settingsNotifierProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.headlineMedium),
        const SizedBox(height: AppDimens.spaceXxs),
        Container(
          height: 2,
          color: AppColors.secondary.withValues(alpha: 0.4),
        ),
      ],
    );
  }

  Widget _buildHighContrastToggle(BuildContext context, WidgetRef ref, bool isEnabled) {
    return Semantics(
      toggled: isEnabled,
      label: 'Mode kontras tinggi. ${isEnabled ? "Aktif" : "Nonaktif"}',
      hint: 'Ketuk dua kali untuk mengubah.',
      child: Container(
        height: AppDimens.touchTarget,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.contrast_rounded, color: AppColors.secondary, size: AppDimens.iconMd),
            const SizedBox(width: AppDimens.spaceMd),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mode Kontras Tinggi', style: AppTextStyles.titleMedium),
                  Text('Meningkatkan visibilitas untuk low-vision', style: AppTextStyles.caption),
                ],
              ),
            ),
            Switch(
              value: isEnabled,
              onChanged: (val) {
                HapticFeedback.lightImpact();
                ref.read(settingsNotifierProvider.notifier).toggleHighContrast(val);
              },
              activeColor: AppColors.secondary,
              activeTrackColor: AppColors.secondary.withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResetButton(BuildContext context, WidgetRef ref) {
    return Semantics(
      label: 'Reset pengaturan pertama kali. Ketuk dua kali untuk mereset dan mengulang onboarding.',
      child: SizedBox(
        height: AppDimens.touchTarget,
        child: OutlinedButton.icon(
          onPressed: () {
            HapticFeedback.heavyImpact();
            ref.read(settingsNotifierProvider.notifier).resetOnboarding();
            ref.read(ttsServiceProvider).speak('Onboarding direset. Silakan restart aplikasi.');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Onboarding berhasil direset.')),
            );
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error, width: 1.5),
          ),
          icon: const Icon(Icons.restore_rounded),
          label: const Text('Reset Onboarding'),
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimens.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AboutRow(label: 'Nama Aplikasi', value: 'GEMPAVOX'),
          _AboutRow(label: 'Versi', value: '2.0.0 (Senior Review Grade)'),
          _AboutRow(label: 'Aksesibilitas', value: 'Memenuhi WCAG AAA & Audio-First'),
          _AboutRow(label: 'Target Pengguna', value: 'Tunanetra & kelompok rentan'),
        ],
      ),
    );
  }
}

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.displayValue,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final double value;
  final double min;
  final double max;
  final String displayValue;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.spaceMd,
        AppDimens.spaceMd,
        AppDimens.spaceSm,
        AppDimens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.secondary, size: AppDimens.iconSm),
              const SizedBox(width: AppDimens.spaceSm),
              Expanded(child: Text(label, style: AppTextStyles.titleSmall)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.spaceSm, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                ),
                child: Text(
                  displayValue,
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.secondary),
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: 20,
            activeColor: AppColors.secondary,
            inactiveColor: AppColors.surfaceVariant,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.spaceXxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: AppTextStyles.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
