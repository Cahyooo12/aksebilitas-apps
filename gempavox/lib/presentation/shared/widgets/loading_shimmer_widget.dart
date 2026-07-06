import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_colors.dart';

/// Widget Shimmer ramah performa yang menarasikan proses memuat data secara otomatis pada mount.
class LoadingShimmerWidget extends ConsumerStatefulWidget {
  const LoadingShimmerWidget({
    super.key,
    this.itemCount = 3,
    this.itemHeight = AppDimens.menuButtonHeight,
  });

  final int itemCount;
  final double itemHeight;

  @override
  ConsumerState<LoadingShimmerWidget> createState() => _LoadingShimmerWidgetState();
}

class _LoadingShimmerWidgetState extends ConsumerState<LoadingShimmerWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller untuk animasi fade pulse
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.3, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Auto-narasi pada mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(ttsServiceProvider).speak('Memuat data, mohon tunggu.');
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
      label: 'Sedang memuat data',
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: AppDimens.spaceSm),
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Opacity(
                opacity: _animation.value,
                child: Container(
                  height: widget.itemHeight,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerBase,
                    borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                    border: Border.all(color: AppColors.shimmerHighlight, width: 1.5),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
