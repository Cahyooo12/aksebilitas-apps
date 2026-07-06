import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// SuccessCelebrationWidget — widget perayaan setelah menyelesaikan modul / simulasi.
class SuccessCelebrationWidget extends ConsumerStatefulWidget {
  const SuccessCelebrationWidget({
    super.key,
    required this.title,
    required this.message,
    required this.narration,
    required this.onContinue,
  });

  final String title;
  final String message;
  final String narration;
  final VoidCallback onContinue;

  @override
  ConsumerState<SuccessCelebrationWidget> createState() =>
      _SuccessCelebrationWidgetState();
}

class _SuccessCelebrationWidgetState
    extends ConsumerState<SuccessCelebrationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut, // spring curve effect
      ),
    );

    _controller.forward();

    // Auto-narasi pada mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(ttsServiceProvider).speak(widget.narration);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.title}. ${widget.message}',
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.screenPadH),
          child: Container(
            padding: const EdgeInsets.all(AppDimens.spaceLg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
              border: Border.all(color: AppColors.secondary, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Spring Icon ──────────────────────────────
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.secondary, width: 3),
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      size: 56,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.spaceLg),

                // ── Teks Judul ───────────────────────────────
                Text(
                  widget.title,
                  style: AppTextStyles.displayMedium.copyWith(color: AppColors.secondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimens.spaceMd),

                // ── Teks Deskripsi ───────────────────────────
                Text(
                  widget.message,
                  style: AppTextStyles.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimens.spaceXxl),

                // ── Tombol Lanjutkan (88dp) ───────────────────
                SizedBox(
                  height: AppDimens.touchTarget,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.onContinue,
                    child: const Text('Lanjutkan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
