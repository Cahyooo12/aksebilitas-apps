import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// AudioPlaybackIndicator — indikator visual ketika TTS sedang memutar suara.
///
/// Layout: 3 bar vertikal kecil berwarna gold yang bergerak naik turun
/// secara bergantian menggunakan animasi staggered.
class AudioPlaybackIndicator extends StatefulWidget {
  const AudioPlaybackIndicator({super.key, required this.isPlaying});

  final bool isPlaying;

  @override
  State<AudioPlaybackIndicator> createState() => _AudioPlaybackIndicatorState();
}

class _AudioPlaybackIndicatorState extends State<AudioPlaybackIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AudioPlaybackIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.isPlaying ? 'Suara sedang diputar' : 'Suara dijeda',
      child: SizedBox(
        width: 32,
        height: 24,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Bar(controller: _controller, begin: 0.2, end: 0.8),
            _Bar(controller: _controller, begin: 0.4, end: 1.0),
            _Bar(controller: _controller, begin: 0.1, end: 0.7),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.controller,
    required this.begin,
    required this.end,
  });

  final AnimationController controller;
  final double begin;
  final double end;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        // Skala tinggi bar naik turun staggered
        final double factor;
        if (controller.isAnimating) {
          final t = controller.value;
          // Buat gerakan sinus naik-turun berdasarkan phase
          factor = begin + (end - begin) * (0.5 + 0.5 * (t * 6.28 + begin).hashCode % 10 / 10);
        } else {
          factor = begin; // idle / flat
        }

        return Container(
          width: 4,
          height: 18 * factor.clamp(0.2, 1.0),
          decoration: BoxDecoration(
            color: controller.isAnimating
                ? AppColors.secondary
                : AppColors.textDisabled,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      },
    );
  }
}
