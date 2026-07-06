import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Reusable Empty State widget yang ramah aksesibilitas (auto-TTS pada mount).
class EmptyStateWidget extends ConsumerStatefulWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.narration,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String narration;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  ConsumerState<EmptyStateWidget> createState() => _EmptyStateWidgetState();
}

class _GempavoxButton extends StatelessWidget {
  const _GempavoxButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimens.touchTarget,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class _EmptyStateWidgetState extends ConsumerState<EmptyStateWidget> {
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
    final showAction = widget.onAction != null && widget.actionLabel != null;

    return Semantics(
      label: '${widget.title}. ${widget.message}',
      child: Container(
        padding: const EdgeInsets.all(AppDimens.spaceLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ExcludeSemantics(
              child: Icon(
                widget.icon,
                size: AppDimens.iconXl + 8,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppDimens.spaceMd),
            Text(
              widget.title,
              style: AppTextStyles.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spaceXs),
            Text(
              widget.message,
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (showAction) ...[
              const SizedBox(height: AppDimens.spaceLg),
              _GempavoxButton(
                label: widget.actionLabel!,
                onPressed: widget.onAction!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
