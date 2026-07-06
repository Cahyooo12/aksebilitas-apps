import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Reusable Error State widget yang ramah aksesibilitas (auto-TTS pada mount).
class ErrorStateWidget extends ConsumerStatefulWidget {
  const ErrorStateWidget({
    super.key,
    required this.title,
    required this.message,
    required this.suggestion,
    required this.narration,
    this.onRetry,
  });

  final String title;
  final String message;
  final String suggestion;
  final String narration;
  final VoidCallback? onRetry;

  @override
  ConsumerState<ErrorStateWidget> createState() => _ErrorStateWidgetState();
}

class _ErrorStateWidgetState extends ConsumerState<ErrorStateWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(ttsServiceProvider).speak(widget.narration);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.title}. ${widget.message}. ${widget.suggestion}',
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spaceLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.5), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.error_outline_rounded,
                size: AppDimens.iconXl + 8,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: AppDimens.spaceMd),
            Text(
              widget.title,
              style: AppTextStyles.headlineMedium.copyWith(color: AppColors.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spaceXs),
            Text(
              widget.message,
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spaceSm),
            Text(
              widget.suggestion,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (widget.onRetry != null) ...[
              const SizedBox(height: AppDimens.spaceLg),
              SizedBox(
                height: AppDimens.touchTarget,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: widget.onRetry!,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.textOnError,
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba Lagi'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
