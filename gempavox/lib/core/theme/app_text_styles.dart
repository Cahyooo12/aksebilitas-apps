import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import 'app_colors.dart';

/// Tipografi GEMPAVOX — PRD Bagian 8.2.
///
/// Menggunakan NotoSans (fallback ke sistem sans-serif) karena:
///   • Dukungan aksara Latin + aksara lokal lengkap
///   • Keterbacaan tinggi pada ukuran kecil
///   • Tersedia sebagai aset bundled (tidak butuh internet)
///
/// Semua ukuran font ≥ 14sp untuk keterbacaan low-vision (PRD 7.3).
/// Line height 1.5× ukuran font sebagai default accessible spacing.
abstract final class AppTextStyles {
  static const String _fontFamily = 'NotoSans';

  // ─────────────────────────────────────────────────────────────
  // DISPLAY — judul layar besar, narasi utama
  // ─────────────────────────────────────────────────────────────
  static const TextStyle displayLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontDisplay,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: -0.5,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontXxl,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.35,
    letterSpacing: -0.3,
  );

  // ─────────────────────────────────────────────────────────────
  // HEADLINE — judul section, nama modul
  // ─────────────────────────────────────────────────────────────
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontXl,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontLg,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontMd,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.45,
  );

  // ─────────────────────────────────────────────────────────────
  // TITLE — label tombol, header kartu
  // ─────────────────────────────────────────────────────────────
  static const TextStyle titleLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontLg,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontMd,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.45,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontSm,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  // ─────────────────────────────────────────────────────────────
  // BODY — konten narasi, deskripsi, teks panjang
  // ─────────────────────────────────────────────────────────────
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontMd,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.6, // lebih lebar untuk keterbacaan teks panjang
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontSm,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.55,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontXs,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  // ─────────────────────────────────────────────────────────────
  // LABEL — badge, chip, tag kecil
  // ─────────────────────────────────────────────────────────────
  static const TextStyle labelLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontSm,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
    letterSpacing: 0.5,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontXs,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
    letterSpacing: 0.5,
  );

  // ─────────────────────────────────────────────────────────────
  // SPECIAL — tombol CTA, teks gold
  // ─────────────────────────────────────────────────────────────
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontLg,
    fontWeight: FontWeight.w700,
    color: AppColors.textOnSecondary,
    height: 1.3,
    letterSpacing: 0.3,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontMd,
    fontWeight: FontWeight.w700,
    color: AppColors.textOnSecondary,
    height: 1.3,
    letterSpacing: 0.3,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _fontFamily,
    fontSize: AppDimens.fontXs,
    fontWeight: FontWeight.w400,
    color: AppColors.textDisabled,
    height: 1.4,
  );

  // ─────────────────────────────────────────────────────────────
  // HELPER: salin style dengan warna kustom
  // ─────────────────────────────────────────────────────────────
  static TextStyle withColor(TextStyle base, Color color) =>
      base.copyWith(color: color);
}
