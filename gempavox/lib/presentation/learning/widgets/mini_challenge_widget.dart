import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/stt_service.dart';
import '../../../core/audio/tts_service.dart';
import '../../../core/audio/voice_command_parser.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/question_entity.dart';
import '../../shared/widgets/voice_command_listener.dart';

/// MiniChallengeWidget — satu pertanyaan cepat berisiko rendah di antara
/// tahap penjelasan dan kuis akhir modul.
///
/// Selalu memberi feedback benar/salah langsung, lalu memanggil
/// [onContinue] untuk maju ke tahap kuis — apapun hasil jawabannya (bukan
/// gerbang kelulusan, hanya pemanasan sebelum kuis).
class MiniChallengeWidget extends ConsumerStatefulWidget {
  const MiniChallengeWidget({
    super.key,
    required this.question,
    required this.onContinue,
  });

  final QuestionEntity question;
  final VoidCallback onContinue;

  @override
  ConsumerState<MiniChallengeWidget> createState() => _MiniChallengeWidgetState();
}

class _MiniChallengeWidgetState extends ConsumerState<MiniChallengeWidget> {
  bool _isListening = false;
  String _recognizedText = '';
  int? _selectedIndex;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _narrate());
  }

  @override
  void dispose() {
    ref.read(sttServiceProvider).stopListening();
    super.dispose();
  }

  Future<void> _narrate() async {
    final tts = ref.read(ttsServiceProvider);
    await tts.stop();
    await tts.speak(
      AppStrings.miniChallengeNarration(
        widget.question.illustrationDescription,
        widget.question.promptText,
        widget.question.options,
      ),
    );
  }

  Future<void> _startVoiceListening() async {
    final tts = ref.read(ttsServiceProvider);
    final stt = ref.read(sttServiceProvider);
    await tts.stop();

    setState(() {
      _isListening = true;
      _recognizedText = '';
    });

    await stt.startListening(
      onResult: (text) => setState(() => _recognizedText = text),
      onFinal: _handleAnswerVoice,
      listenFor: const Duration(seconds: 6),
    );
  }

  void _handleAnswerVoice(String text) {
    _cleanupStt();
    final normalized = text.toLowerCase();
    final options = widget.question.options;

    for (var i = 0; i < options.length; i++) {
      final letter = String.fromCharCode('a'.codeUnitAt(0) + i);
      if (normalized.contains(letter) || normalized.contains(options[i].toLowerCase())) {
        _selectAnswer(i);
        return;
      }
    }
    if (widget.question.type == QuestionType.trueFalse) {
      if (normalized.contains('benar')) {
        _selectAnswer(0);
        return;
      }
      if (normalized.contains('salah')) {
        _selectAnswer(1);
        return;
      }
    }

    final parsed = VoiceCommandParser.parse(text);
    if (parsed.command == VoiceCommand.repeat) {
      _narrate();
    } else {
      ref.read(ttsServiceProvider).speak(
          'Jawaban tidak dikenali. Ucapkan huruf pilihan, misalnya A, atau kata benar atau salah.');
    }
  }

  void _cleanupStt() {
    ref.read(sttServiceProvider).stopListening();
    if (mounted) {
      setState(() {
        _isListening = false;
        _recognizedText = '';
      });
    }
  }

  Future<void> _selectAnswer(int index) async {
    if (_answered) return;
    HapticFeedback.lightImpact();
    setState(() {
      _selectedIndex = index;
      _answered = true;
    });

    final isCorrect = index == widget.question.correctOptionIndex;
    final tts = ref.read(ttsServiceProvider);
    await tts.speak(isCorrect
        ? 'Benar! ${widget.question.explanationText}'
        : 'Kurang tepat. ${widget.question.explanationText}');
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppDimens.screenPadH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt_rounded, color: AppColors.secondary),
                  const SizedBox(width: AppDimens.spaceXs),
                  Text('Tantangan Singkat', style: AppTextStyles.bodySmall),
                ],
              ),
              const SizedBox(height: AppDimens.spaceLg),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Semantics(
                        label: q.illustrationDescription,
                        child: ExcludeSemantics(
                          child: Container(
                            padding: const EdgeInsets.all(AppDimens.spaceMd),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.image_rounded,
                                    color: AppColors.textSecondary, size: AppDimens.iconLg),
                                const SizedBox(width: AppDimens.spaceSm),
                                Expanded(
                                  child: Text(q.illustrationDescription,
                                      style: AppTextStyles.bodySmall),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimens.spaceMd),
                      Text(
                        q.promptText,
                        style: AppTextStyles.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimens.spaceLg),
                      ...List.generate(q.options.length, (i) {
                        final isSelected = _selectedIndex == i;
                        final isCorrectOption = i == q.correctOptionIndex;
                        final letter = String.fromCharCode('A'.codeUnitAt(0) + i);

                        Color? bg;
                        if (_answered && isSelected) {
                          bg = isCorrectOption ? AppColors.success : AppColors.error;
                        } else if (_answered && isCorrectOption) {
                          bg = AppColors.success.withValues(alpha: 0.4);
                        }

                        final semanticExtra = _answered
                            ? (isSelected
                                ? (isCorrectOption ? ", jawaban benar" : ", jawaban salah")
                                : (isCorrectOption ? ", ini jawaban yang benar" : ""))
                            : "";

                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppDimens.spaceSm),
                          child: Semantics(
                            button: true,
                            selected: isSelected,
                            label: '$letter: ${q.options[i]}$semanticExtra',
                            child: SizedBox(
                              height: AppDimens.touchTarget,
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _answered ? null : () => _selectAnswer(i),
                                style: bg != null
                                    ? ElevatedButton.styleFrom(
                                        backgroundColor: bg,
                                        disabledBackgroundColor: bg,
                                      )
                                    : null,
                                child: Text('$letter: ${q.options[i]}', textAlign: TextAlign.center),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.spaceMd),
              if (!_answered)
                SizedBox(
                  height: AppDimens.touchTarget,
                  child: ElevatedButton.icon(
                    onPressed: _startVoiceListening,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.tertiary),
                    icon: const Icon(Icons.mic_rounded),
                    label: const Text('Jawab dengan Suara'),
                  ),
                )
              else
                SizedBox(
                  height: AppDimens.touchTarget,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: widget.onContinue,
                    icon: const Icon(Icons.skip_next_rounded),
                    label: const Text('Lanjut ke Kuis'),
                  ),
                ),
            ],
          ),
        ),
        VoiceCommandListener(
          isListening: _isListening,
          recognizedText: _recognizedText,
          onCancel: _cleanupStt,
        ),
      ],
    );
  }
}
