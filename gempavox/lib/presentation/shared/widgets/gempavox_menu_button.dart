import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// GempavoxMenuButton — Tombol menu utama 88dp audio-first.
///
/// Desain PRD 7.2 & 8.3:
///   • Touch target MINIMUM 88 dp (height) — PRD 7.2 aksesibilitas motor
///   • Angka urutan menu ditampilkan besar di sebelah kiri (navigasi suara:
///     "Ucapkan nomor atau nama menu")
///   • Semantics label lengkap untuk TalkBack/VoiceOver
///   • Haptic feedback (light impact) saat ditekan; heavy impact jika locked
///   • Animasi scale + warna saat pressed (micro-animation PRD 8.4)
///   • InkWell digunakan (bukan GestureDetector) untuk aksesibilitas keyboard
///
/// Perbaikan:
///   • [onTap] sekarang nullable (VoidCallback?) — null berarti tidak ada aksi
///   • Saat [isLocked] dan diklik → TTS 'Fitur ini belum tersedia' +
///     HapticFeedback.heavyImpact
///   • Elemen dekoratif (index badge, chevron) dibungkus [ExcludeSemantics]
///
/// Parameter:
///   [icon]          — Ikon menu
///   [label]         — Nama menu (teks besar)
///   [subtitle]      — Deskripsi singkat menu
///   [accentColor]   — Warna aksen unik per menu
///   [menuIndex]     — Nomor urut (1-5) untuk navigasi suara
///   [semanticsHint] — Penjelasan aksi untuk screen reader
///   [isLocked]      — true → tampilkan badge "Segera Hadir"
///   [onTap]         — Callback ketuk (nullable; null = non-interaktif)
class GempavoxMenuButton extends ConsumerStatefulWidget {
  const GempavoxMenuButton({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    required this.menuIndex,
    required this.semanticsHint,
    this.onTap,
    this.isLocked = false,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color accentColor;
  final int menuIndex;
  final String semanticsHint;
  final VoidCallback? onTap;
  final bool isLocked;

  @override
  ConsumerState<GempavoxMenuButton> createState() =>
      _GempavoxMenuButtonState();
}

class _GempavoxMenuButtonState extends ConsumerState<GempavoxMenuButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  static const _pressedScale = 0.97;
  static const _animDuration = Duration(milliseconds: 120);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _animDuration,
      reverseDuration: _animDuration,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: _pressedScale).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails _) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  /// Callback utama saat tombol diklik.
  ///
  /// Jika [isLocked]:
  ///   → Haptic heavyImpact + TTS 'Fitur ini belum tersedia'
  /// Jika tidak locked dan [onTap] tersedia:
  ///   → Haptic lightImpact + panggil onTap
  void _handleTap() {
    if (widget.isLocked) {
      HapticFeedback.heavyImpact();
      final tts = ref.read(ttsServiceProvider);
      tts.speak('Fitur ini belum tersedia');
      return;
    }

    if (widget.onTap != null) {
      HapticFeedback.lightImpact();
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spaceSm),
      child: Semantics(
        button: true,
        label:
            'Menu ${widget.menuIndex}: ${widget.label}. ${widget.semanticsHint}',
        hint: widget.isLocked
            ? 'Fitur ini belum tersedia'
            : 'Ketuk dua kali untuk membuka',
        enabled: !widget.isLocked,
        child: ScaleTransition(
          scale: _scaleAnimation,
          // InkWell (bukan GestureDetector) untuk aksesibilitas keyboard.
          // Wrapped dalam Material agar ripple terlihat di atas surface.
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            child: InkWell(
              onTapDown: _onTapDown,
              onTapUp: _onTapUp,
              onTapCancel: _onTapCancel,
              onTap: _handleTap,
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
              splashColor: widget.isLocked
                  ? Colors.transparent
                  : widget.accentColor.withValues(alpha: 0.15),
              highlightColor: widget.isLocked
                  ? Colors.transparent
                  : widget.accentColor.withValues(alpha: 0.08),
              child: AnimatedContainer(
                duration: _animDuration,
                height: AppDimens.menuButtonHeight,
                decoration: BoxDecoration(
                  color: widget.isLocked
                      ? AppColors.surface.withValues(alpha: 0.5)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(
                    color: widget.isLocked
                        ? AppColors.border.withValues(alpha: 0.4)
                        : widget.accentColor.withValues(alpha: 0.45),
                    width: AppDimens.menuButtonBorderWidth,
                  ),
                  boxShadow: widget.isLocked
                      ? null
                      : [
                          BoxShadow(
                            color:
                                widget.accentColor.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    // ── Nomor urut (dekoratif → ExcludeSemantics) ──
                    ExcludeSemantics(child: _buildIndexBadge()),
                    const SizedBox(width: AppDimens.spaceMd),

                    // ── Ikon ─────────────────────────────────────
                    _buildIconContainer(),
                    const SizedBox(width: AppDimens.spaceMd),

                    // ── Label & subtitle ─────────────────────────
                    Expanded(child: _buildTextColumn()),

                    // ── Chevron / lock (dekoratif → ExcludeSemantics) ──
                    ExcludeSemantics(child: _buildTrailing()),
                    const SizedBox(width: AppDimens.spaceMd),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Badge nomor urut di sisi kiri tombol.
  Widget _buildIndexBadge() {
    return Container(
      width: 48,
      height: AppDimens.menuButtonHeight,
      decoration: BoxDecoration(
        color: widget.isLocked
            ? AppColors.surfaceVariant.withValues(alpha: 0.5)
            : widget.accentColor.withValues(alpha: 0.15),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppDimens.radiusLg),
          bottomLeft: Radius.circular(AppDimens.radiusLg),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        '${widget.menuIndex}',
        style: AppTextStyles.headlineLarge.copyWith(
          color:
              widget.isLocked ? AppColors.textDisabled : widget.accentColor,
          fontSize: 22,
        ),
      ),
    );
  }

  /// Container ikon menu.
  Widget _buildIconContainer() {
    return Container(
      width: AppDimens.iconXl,
      height: AppDimens.iconXl,
      decoration: BoxDecoration(
        color: widget.isLocked
            ? AppColors.surfaceVariant.withValues(alpha: 0.3)
            : widget.accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Icon(
        widget.icon,
        size: AppDimens.menuButtonIconSize,
        color: widget.isLocked ? AppColors.textDisabled : widget.accentColor,
      ),
    );
  }

  /// Kolom teks label + subtitle.
  Widget _buildTextColumn() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.titleLarge.copyWith(
            color: widget.isLocked
                ? AppColors.textDisabled
                : AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          widget.isLocked ? 'Segera Hadir' : widget.subtitle,
          style: AppTextStyles.bodySmall.copyWith(
            color: widget.isLocked
                ? AppColors.textDisabled
                : AppColors.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Ikon trailing: lock jika terkunci, chevron jika tidak.
  Widget _buildTrailing() {
    if (widget.isLocked) {
      return const Icon(
        Icons.lock_outline_rounded,
        size: AppDimens.iconSm,
        color: AppColors.textDisabled,
      );
    }
    return Icon(
      Icons.chevron_right_rounded,
      size: AppDimens.iconMd,
      color: widget.accentColor.withValues(alpha: 0.7),
    );
  }
}
