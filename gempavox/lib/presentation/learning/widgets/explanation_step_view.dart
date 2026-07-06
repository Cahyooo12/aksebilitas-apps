import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/module_progress_entity.dart';
import '../../shared/widgets/audio_playback_indicator.dart';
import '../content/lesson_section_content.dart';

/// ExplanationStepView — tahap section-by-section narasi TTS modul
/// (tahap [LessonStep.explanation]). Ekstraksi dari `ModuleContentScreen`
/// versi MVP, kini menyimpan progres section secara nyata via
/// `UpdateModuleProgressUseCase` (sebelumnya tidak pernah dipanggil).
class ExplanationStepView extends ConsumerStatefulWidget {
  const ExplanationStepView({
    super.key,
    required this.moduleId,
    required this.moduleTitle,
    required this.sections,
    required this.initialSectionIndex,
    required this.onAllSectionsCompleted,
  });

  final ModuleId moduleId;
  final String moduleTitle;
  final List<LessonSectionContent> sections;
  final int initialSectionIndex;
  final VoidCallback onAllSectionsCompleted;

  @override
  ConsumerState<ExplanationStepView> createState() => _ExplanationStepViewState();
}

class _ExplanationStepViewState extends ConsumerState<ExplanationStepView> {
  late int _currentSectionIndex;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _currentSectionIndex = widget.initialSectionIndex.clamp(0, widget.sections.length - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) => _playContent());
  }

  @override
  void dispose() {
    ref.read(ttsServiceProvider).stop();
    super.dispose();
  }

  LessonSectionContent get _currentSection => widget.sections[_currentSectionIndex];

  Future<void> _playContent() async {
    if (!mounted) return;
    setState(() => _isPlaying = true);

    final tts = ref.read(ttsServiceProvider);
    await tts.stop();

    final narration = '${AppStrings.moduleContentNarration(
      widget.moduleTitle,
      _currentSectionIndex + 1,
      widget.sections.length,
    )} ${_currentSection.text}';

    await tts.speak(narration);

    await Future<void>.delayed(const Duration(milliseconds: 1000));
    _checkPlaybackStatus();
  }

  void _checkPlaybackStatus() {
    if (!mounted) return;
    final tts = ref.read(ttsServiceProvider);
    setState(() => _isPlaying = tts.isSpeaking);
    if (_isPlaying) {
      Future<void>.delayed(const Duration(milliseconds: 1000), _checkPlaybackStatus);
    }
  }

  void _stopContent() {
    ref.read(ttsServiceProvider).stop();
    if (mounted) setState(() => _isPlaying = false);
  }

  Future<void> _nextSection() async {
    _stopContent();

    // Simpan section yang baru selesai — mengaktifkan tracking yang
    // sebelumnya tidak pernah dipanggil sama sekali.
    final userId = ref.read(currentUserIdProvider);
    final useCase = ref.read(updateModuleProgressUseCaseProvider);
    await useCase.call(
      userId: userId,
      moduleId: widget.moduleId,
      sectionId: _currentSection.id,
    );

    if (!mounted) return;

    if (_currentSectionIndex < widget.sections.length - 1) {
      setState(() => _currentSectionIndex++);
      _playContent();
    } else {
      widget.onAllSectionsCompleted();
    }
  }

  void _prevSection() {
    _stopContent();
    if (_currentSectionIndex > 0) {
      setState(() => _currentSectionIndex--);
      _playContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.screenPadH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bagian ${_currentSectionIndex + 1} dari ${widget.sections.length}',
                style: AppTextStyles.bodySmall,
              ),
              AudioPlaybackIndicator(isPlaying: _isPlaying),
            ],
          ),
          const SizedBox(height: AppDimens.spaceSm),
          LinearProgressIndicator(
            value: (_currentSectionIndex + 1) / widget.sections.length,
            backgroundColor: AppColors.surface,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.tertiary),
          ),
          const SizedBox(height: AppDimens.spaceLg),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppDimens.spaceMd),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _currentSection.title,
                        style: AppTextStyles.headlineMedium.copyWith(color: AppColors.secondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimens.spaceMd),
                      Text(
                        _currentSection.text,
                        style: AppTextStyles.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.spaceLg),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: AppDimens.touchTarget,
                  child: OutlinedButton.icon(
                    onPressed: _prevSection,
                    icon: const Icon(Icons.skip_previous_rounded),
                    label: const Text('Kembali'),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.spaceSm),
              Expanded(
                child: SizedBox(
                  height: AppDimens.touchTarget,
                  child: ElevatedButton.icon(
                    onPressed: _nextSection,
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(
                      _currentSectionIndex == widget.sections.length - 1 ? 'Selesai' : 'Lanjut',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spaceSm),
          SizedBox(
            height: AppDimens.touchTarget,
            child: OutlinedButton.icon(
              onPressed: _playContent,
              icon: const Icon(Icons.volume_up_rounded, color: AppColors.secondary),
              label: const Text('Ulangi Audio Bagian Ini'),
            ),
          ),
        ],
      ),
    );
  }
}
