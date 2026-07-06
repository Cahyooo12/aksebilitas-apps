import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/tts_service.dart';
import '../../core/audio/stt_service.dart';
import '../../core/audio/voice_command_parser.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/simulation_session_entity.dart';
import '../shared/widgets/gempavox_scaffold.dart';
import '../shared/widgets/voice_command_listener.dart';
import 'simulation_provider.dart';

/// Data konfigurasi tiap level simulasi.
class _LevelInfo {
  const _LevelInfo({
    required this.level,
    required this.title,
    required this.subtitle,
    required this.isActive,
  });
  final SimulationLevel level;
  final String title;
  final String subtitle;
  final bool isActive;
}

const _levels = [
  _LevelInfo(
    level: SimulationLevel.level1,
    title: 'Level 1: Dalam Ruangan',
    subtitle: 'Gempa saat Anda berada di dalam rumah atau gedung',
    isActive: true,
  ),
  _LevelInfo(
    level: SimulationLevel.level2,
    title: 'Level 2: Luar Ruangan',
    subtitle: 'Gempa saat Anda berada di luar gedung atau di jalanan',
    isActive: true,
  ),
  _LevelInfo(
    level: SimulationLevel.level3,
    title: 'Level 3: Gempa + Kebakaran',
    subtitle: 'Skenario kompleks dengan ancaman ganda',
    isActive: false,
  ),
  _LevelInfo(
    level: SimulationLevel.level4,
    title: 'Level 4: Lokasi Publik',
    subtitle: 'Gempa di tempat umum (mal, stasiun, dsb.)',
    isActive: false,
  ),
  _LevelInfo(
    level: SimulationLevel.level5,
    title: 'Level 5: Gempa + Tsunami',
    subtitle: 'Skenario paling kompleks untuk daerah pesisir',
    isActive: false,
  ),
];

/// SimulationScreen — Simulasi Gempa (5 Level, 2 aktif di MVP).
class SimulationScreen extends ConsumerStatefulWidget {
  const SimulationScreen({super.key});

  @override
  ConsumerState<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends ConsumerState<SimulationScreen> {
  bool _isListening = false;
  String _recognizedText = '';
  _LevelInfo? _confirmingLevel;

  @override
  Widget build(BuildContext context) {
    // Listen to changes in SimulationNotifier to navigate on start
    ref.listen<SimulationState>(
      simulationNotifierProvider,
      (previous, next) {
        if (next is SimulationInProgress) {
          // TODO V2: Navigasi ke SimulationActiveScreen
          // context.push('${AppRoutes.simulation}/${next.session.level.name}');
          ref.read(ttsServiceProvider).speak(
                'Memulai simulasi ${next.session.level == SimulationLevel.level1 ? "Level satu" : "Level dua"}.',
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Memulai Sesi Simulasi: ${next.session.level.name}'),
            ),
          );
        }
      },
    );

    return Stack(
      children: [
        GempavoxScaffold(
          title: 'Simulasi Gempa',
          screenNarration: AppStrings.simulationNarration,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.screenPadH,
              vertical: AppDimens.screenPadV,
            ),
            itemCount: _levels.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppDimens.spaceSm),
            itemBuilder: (context, index) {
              final info = _levels[index];
              return _LevelCard(
                info: info,
                index: index + 1,
                onStart: info.isActive ? () => _promptStartConfirmation(info) : null,
              );
            },
          ),
        ),
        // STT Overlay panel jika sedang mendengarkan konfirmasi suara
        VoiceCommandListener(
          isListening: _isListening,
          recognizedText: _recognizedText,
          onCancel: _cancelConfirmation,
        ),
      ],
    );
  }

  /// Aktifkan konfirmasi suara (TTS + STT) tanpa dialog menyulitkan.
  Future<void> _promptStartConfirmation(_LevelInfo info) async {
    setState(() {
      _confirmingLevel = info;
    });

    final tts = ref.read(ttsServiceProvider);
    final stt = ref.read(sttServiceProvider);

    // 1. Matikan narasi lain & ucapkan konfirmasi
    await tts.speak(AppStrings.simulationConfirm(info.title));

    // 2. Beri jeda kecil agar TTS selesai berbicara sebelum mic menyala
    await Future<void>.delayed(const Duration(milliseconds: 4000));

    if (!mounted || _confirmingLevel != info) return;

    // 3. Mulai mendengarkan ucapan user ("ya" / "batal")
    setState(() {
      _isListening = true;
      _recognizedText = '';
    });

    await stt.startListening(
      onResult: (text) {
        setState(() {
          _recognizedText = text;
        });
      },
      onFinal: (text) {
        _handleVoiceConfirmation(text);
      },
      listenFor: const Duration(seconds: 5),
    );
  }

  void _handleVoiceConfirmation(String rawText) {
    if (_confirmingLevel == null) return;

    final parsed = VoiceCommandParser.parse(rawText);

    if (parsed.command == VoiceCommand.affirm) {
      // User setuju
      _confirmStart();
    } else {
      // User membatalkan atau tidak mengerti
      _cancelConfirmation();
    }
  }

  void _confirmStart() {
    if (_confirmingLevel == null) return;
    final level = _confirmingLevel!.level;
    _cleanupStt();

    ref.read(simulationNotifierProvider.notifier).startSimulation(level);
  }

  void _cancelConfirmation() {
    _cleanupStt();
    ref.read(ttsServiceProvider).speak('Dibatalkan. Kembali ke daftar level.');
  }

  void _cleanupStt() {
    ref.read(sttServiceProvider).stopListening();
    if (mounted) {
      setState(() {
        _isListening = false;
        _confirmingLevel = null;
        _recognizedText = '';
      });
    }
  }

  @override
  void dispose() {
    _cleanupStt();
    super.dispose();
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.info,
    required this.index,
    this.onStart,
  });

  final _LevelInfo info;
  final int index;
  final VoidCallback? onStart;

  Color get _badgeColor => info.isActive
      ? (info.level == SimulationLevel.level1
          ? AppColors.levelEasy
          : AppColors.levelMedium)
      : AppColors.levelLocked;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: info.isActive,
      label: '${info.title}. ${info.subtitle}. '
          '${info.isActive ? "Aktif, ketuk dua kali untuk memilih" : "Terkunci, segera hadir"}',
      hint: info.isActive ? 'Mulai simulasi' : 'Tidak tersedia',
      enabled: info.isActive,
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spaceMd),
        decoration: BoxDecoration(
          color: info.isActive ? AppColors.surface : AppColors.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(
            color: _badgeColor.withValues(alpha: info.isActive ? 0.55 : 0.2),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExcludeSemantics(child: _buildLevelBadge()),
                const SizedBox(width: AppDimens.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.title,
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: info.isActive
                              ? AppColors.textPrimary
                              : AppColors.textDisabled,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        info.subtitle,
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (!info.isActive)
                  ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.spaceSm,
                        vertical: AppDimens.spaceXxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'Segera\nHadir',
                        style: AppTextStyles.caption,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            if (info.isActive) ...[
              const SizedBox(height: AppDimens.spaceMd),
              SizedBox(
                height: AppDimens.touchTarget,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow_rounded, size: 24),
                  label: const Text('Mulai Simulasi'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLevelBadge() {
    return Container(
      width: AppDimens.levelBadgeSize,
      height: AppDimens.levelBadgeSize,
      decoration: BoxDecoration(
        color: _badgeColor.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: _badgeColor, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        'L$index',
        style: AppTextStyles.labelLarge.copyWith(color: _badgeColor),
      ),
    );
  }
}
