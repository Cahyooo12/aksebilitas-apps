import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_service.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// GempavoxScaffold — Scaffold dasar audio-first GEMPAVOX.
///
/// Setiap layar yang menggunakan widget ini akan OTOMATIS menarasikan
/// [screenNarration] **hanya saat pertama kali dibuka**, BUKAN saat
/// pengguna kembali dari layar berikutnya (back-navigation).
///
/// Mekanisme:
///   • [_hasNarrated] flag mencegah narasi ulang otomatis.
///   • [didChangeDependencies] + [ModalRoute.isCurrent] memastikan narasi
///     hanya terjadi ketika route ini benar-benar aktif dan belum pernah
///     dinarasikan.
///   • Tombol "Ulangi" tetap tersedia kapan saja untuk narasi manual.
///
/// Prinsip UX audio-first (PRD 7.1):
///   • Narasi layar = judul + daftar opsi → pengguna tahu konteks tanpa
///     bergantung visual sama sekali.
///   • Tombol "Ulangi" selalu tersedia di AppBar untuk narasi ulang.
///   • Tombol kembali dinarasikan "Kembali ke layar sebelumnya".
///
/// Parameter:
///   [title]           — Judul layar (ditampilkan di AppBar & dinarasikan)
///   [screenNarration] — Teks lengkap yang dinarasikan saat layar dibuka
///   [child]           — Konten layar
///   [showBackButton]  — true untuk layar non-home (default: true)
///   [actions]         — Widget tambahan di AppBar (opsional)
class GempavoxScaffold extends ConsumerStatefulWidget {
  const GempavoxScaffold({
    super.key,
    required this.title,
    required this.screenNarration,
    required this.child,
    this.showBackButton = true,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  final String title;
  final String screenNarration;
  final Widget child;
  final bool showBackButton;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  @override
  ConsumerState<GempavoxScaffold> createState() => _GempavoxScaffoldState();
}

class _GempavoxScaffoldState extends ConsumerState<GempavoxScaffold> {
  /// Flag untuk mencegah narasi ulang saat back-navigation.
  /// Hanya di-set true setelah narasi pertama berhasil dipicu.
  bool _hasNarrated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Cek apakah route ini sedang aktif (isCurrent) dan belum pernah
    // dinarasikan. Ini mencegah narasi ulang saat:
    //   1. Pengguna kembali dari layar berikutnya (pop → isCurrent true,
    //      tapi _hasNarrated sudah true).
    //   2. Route masih tertumpuk di bawah (isCurrent false).
    if (!_hasNarrated) {
      final route = ModalRoute.of(context);
      // Route bisa null dalam widget test; fallback ke narasi langsung.
      final isCurrent = route?.isCurrent ?? true;

      if (isCurrent) {
        _hasNarrated = true;
        // Post-frame callback agar TTS tidak bersaing dengan animasi navigasi.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _narrateScreen();
          }
        });
      }
    }
  }

  /// Narasikan teks layar via TTS.
  Future<void> _narrateScreen() async {
    final tts = ref.read(ttsServiceProvider);
    await tts.speak(widget.screenNarration);
  }

  /// Callback tombol "Ulangi" — selalu tersedia untuk narasi manual.
  Future<void> _repeatNarration() async {
    final tts = ref.read(ttsServiceProvider);
    await tts.speak(widget.screenNarration);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: _buildAppBar(context),
      body: widget.child,
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: widget.bottomNavigationBar,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primaryDark,
      leading: widget.showBackButton
          ? Semantics(
              label: 'Kembali ke layar sebelumnya',
              button: true,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                iconSize: AppDimens.appBarIconSize,
                color: AppColors.textPrimary,
                onPressed: () {
                  final tts = ref.read(ttsServiceProvider);
                  tts.stop();
                  Navigator.of(context).maybePop();
                },
                tooltip: 'Kembali',
              ),
            )
          : null,
      // Semantics header: true → screen reader mengumumkan sebagai heading.
      title: Semantics(
        header: true,
        child: Text(
          widget.title,
          style: AppTextStyles.headlineMedium,
        ),
      ),
      actions: [
        // Tombol ulangi narasi — SELALU tersedia (PRD 7.1)
        Semantics(
          label: 'Ulangi narasi layar ini',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.volume_up_rounded),
            iconSize: AppDimens.appBarIconSize,
            color: AppColors.secondary,
            onPressed: _repeatNarration,
            tooltip: 'Ulangi',
          ),
        ),
        ...?widget.actions,
      ],
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.divider,
        ),
      ),
    );
  }
}
