/// Konstanta dimensi & spacing GEMPAVOX — PRD Bagian 8.2 & 7.2.
///
/// Touch target minimum 88 dp sesuai rekomendasi aksesibilitas untuk pengguna
/// motor impairment dan layar besar. Semua interaktif elemen HARUS ≥ [touchTarget].
abstract final class AppDimens {
  // ─────────────────────────────────────────────────────────────
  // TOUCH TARGET (aksesibilitas PRD 7.2)
  // ─────────────────────────────────────────────────────────────
  /// Touch target minimum untuk semua elemen interaktif. WAJIB ≥ 88 dp.
  static const double touchTarget = 88.0;
  static const double touchTargetSmall = 48.0; // untuk ikon pendamping

  // ─────────────────────────────────────────────────────────────
  // SPACING SYSTEM (kelipatan 8)
  // ─────────────────────────────────────────────────────────────
  static const double spaceXxs = 4.0;
  static const double spaceXs = 8.0;
  static const double spaceSm = 12.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 32.0;
  static const double spaceXxl = 48.0;
  static const double spaceXxxl = 64.0;

  // ─────────────────────────────────────────────────────────────
  // BORDER RADIUS
  // ─────────────────────────────────────────────────────────────
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusRound = 100.0; // pill / circular

  // ─────────────────────────────────────────────────────────────
  // ICON SIZE
  // ─────────────────────────────────────────────────────────────
  static const double iconSm = 20.0;
  static const double iconMd = 28.0;
  static const double iconLg = 40.0;
  static const double iconXl = 56.0;

  // ─────────────────────────────────────────────────────────────
  // MENU BUTTON (GempavoxMenuButton)
  // ─────────────────────────────────────────────────────────────
  static const double menuButtonHeight = 88.0;     // = touchTarget
  static const double menuButtonIconSize = 40.0;
  static const double menuButtonBorderWidth = 2.0;

  // ─────────────────────────────────────────────────────────────
  // CARD
  // ─────────────────────────────────────────────────────────────
  static const double cardPaddingH = 16.0;
  static const double cardPaddingV = 14.0;
  static const double cardElevation = 0.0; // flat; pakai border

  // ─────────────────────────────────────────────────────────────
  // APP BAR
  // ─────────────────────────────────────────────────────────────
  static const double appBarHeight = 64.0;
  static const double appBarIconSize = 28.0;

  // ─────────────────────────────────────────────────────────────
  // SCREEN HORIZONTAL PADDING
  // ─────────────────────────────────────────────────────────────
  static const double screenPadH = 20.0;
  static const double screenPadV = 24.0;

  // ─────────────────────────────────────────────────────────────
  // FONT SIZE (referensi — lihat AppTextStyles untuk full style)
  // ─────────────────────────────────────────────────────────────
  static const double fontXs = 12.0;
  static const double fontSm = 14.0;
  static const double fontMd = 16.0;
  static const double fontLg = 18.0;
  static const double fontXl = 22.0;
  static const double fontXxl = 28.0;
  static const double fontDisplay = 36.0;

  // ─────────────────────────────────────────────────────────────
  // LEVEL BADGE (Simulasi Gempa)
  // ─────────────────────────────────────────────────────────────
  static const double levelBadgeSize = 40.0;
  static const double levelCardHeight = 96.0;

  // ─────────────────────────────────────────────────────────────
  // PROGRESS BAR
  // ─────────────────────────────────────────────────────────────
  static const double progressBarHeight = 8.0;
  static const double progressBarHeightLg = 12.0;

  // ─────────────────────────────────────────────────────────────
  // ANIMATION DURATION
  // ─────────────────────────────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animMid = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);
}
