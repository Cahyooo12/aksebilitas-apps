import 'package:flutter/material.dart';

import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Bottom overlay widget yang muncul saat voice command / STT aktif mendengarkan.
class VoiceCommandListener extends StatefulWidget {
  const VoiceCommandListener({
    super.key,
    required this.isListening,
    required this.recognizedText,
    required this.onCancel,
  });

  final bool isListening;
  final String recognizedText;
  final VoidCallback onCancel;

  @override
  State<VoiceCommandListener> createState() => _VoiceCommandListenerState();
}

class _VoiceCommandListenerState extends State<VoiceCommandListener>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isListening) return const SizedBox.shrink();

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Semantics(
        label: 'Panel perintah suara aktif. Sedang mendengarkan ucapan Anda.',
        child: Container(
          padding: const EdgeInsets.all(AppDimens.spaceLg),
          decoration: const BoxDecoration(
            color: AppColors.scrimHeavy,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radiusXl)),
            border: Border(top: BorderSide(color: AppColors.borderActive, width: 2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Pulse Mic Icon ──────────────────────────────
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _animation.value,
                    child: Container(
                      padding: const EdgeInsets.all(AppDimens.spaceMd),
                      decoration: const BoxDecoration(
                        color: AppColors.tertiary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mic_rounded,
                        size: 32,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppDimens.spaceLg),

              // ── Teks Pembantu ────────────────────────────────
              Text(
                'Saya sedang mendengarkan...',
                style: AppTextStyles.headlineSmall.copyWith(color: AppColors.secondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spaceXs),

              // ── Recognized Text ──────────────────────────────
              Container(
                constraints: const BoxConstraints(minHeight: 40),
                alignment: Alignment.center,
                child: Text(
                  widget.recognizedText.isEmpty
                      ? '"Ucapkan perintah seperti mulai, lanjut, atau kembali"'
                      : '"${widget.recognizedText}"',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontStyle: widget.recognizedText.isEmpty
                        ? FontStyle.italic
                        : FontStyle.normal,
                    color: widget.recognizedText.isEmpty
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: AppDimens.spaceLg),

              // ── Tombol Batal (88dp) ──────────────────────────
              SizedBox(
                height: AppDimens.touchTarget,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: widget.onCancel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border, width: 1.5),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 24),
                  label: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
