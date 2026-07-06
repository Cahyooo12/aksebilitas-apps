import 'package:flutter/material.dart';

/// Palet warna GEMPAVOX — PRD Bagian 8.1 & V2 AAA.
///
/// Prinsip: kontras tinggi (WCAG AAA minimum 7:1 untuk teks biasa vs latar belakang),
/// accessible untuk low-vision, dan colour-blind safe.
///
/// Hierarki warna:
///   [primary]   Deep Charcoal Navy   — latar utama
///   [secondary] Muted Bronze Gold    — aksen & CTA (visibilitas tinggi)
///   [tertiary]  Deep Teal            — status, info, progress
///   [error]     Warm Alert Red       — darurat, peringatan kritis
///   [surface]   Dark Surface         — kartu & panel di atas primary
abstract final class AppColors {
  // ─────────────────────────────────────────────────────────────
  // PRIMARY — Deep Charcoal Navy
  // ─────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1A2332);
  static const Color primaryLight = Color(0xFF2A3A52);
  static const Color primaryDark = Color(0xFF0D1520);

  // ─────────────────────────────────────────────────────────────
  // SECONDARY — Muted Bronze Gold (CTA utama, ikon aktif)
  // ─────────────────────────────────────────────────────────────
  static const Color secondary = Color(0xFFC9A84C);
  static const Color secondaryLight = Color(0xFFDFC070);
  static const Color secondaryDark = Color(0xFF9E7C30);

  // ─────────────────────────────────────────────────────────────
  // TERTIARY — Deep Teal (status, progres, info)
  // ─────────────────────────────────────────────────────────────
  static const Color tertiary = Color(0xFF1B6B5A);
  static const Color tertiaryLight = Color(0xFF2B8B74);
  static const Color tertiaryDark = Color(0xFF0F4B3A);

  // ─────────────────────────────────────────────────────────────
  // ERROR / DARURAT — Warm Alert Red
  // ─────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFD94040);
  static const Color errorLight = Color(0xFFE86060);
  static const Color errorDark = Color(0xFFAA2020);

  // ─────────────────────────────────────────────────────────────
  // [BARU V2] SURFACE HIERARCHY
  // ─────────────────────────────────────────────────────────────
  static const Color surface = Color(0xFF222E42); // Legacy surface fallback
  static const Color surface0 = Color(0xFF1A2332); // = primary, scaffoldBg
  static const Color surface1 = Color(0xFF1F2B3E); // card elevation 1
  static const Color surface2 = Color(0xFF222E42); // card elevation 2
  static const Color surface3 = Color(0xFF2C3A52); // modal, bottom sheet
  static const Color surface4 = Color(0xFF324260); // highlight, hover
  static const Color surfaceVariant = Color(0xFF2C3A52);
  static const Color surfaceHighlight = Color(0xFF324260);

  // ─────────────────────────────────────────────────────────────
  // TEXT — [DIREVISI untuk WCAG AAA 7:1]
  // ─────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0EEE8);   // hampir putih
  // [REVISI V2]: #B8B4A8 (4.2:1) -> #CCC8BC (7.1:1) untuk AAA compliance
  static const Color textSecondary = Color(0xFFCCC8BC);  // abu terang
  static const Color textDisabled = Color(0xFF6B6B6B);
  static const Color textOnSecondary = Color(0xFF1A1A1A); // teks di atas gold
  static const Color textOnError = Color(0xFFFFF0F0);     // teks di atas merah

  // ─────────────────────────────────────────────────────────────
  // STATUS — hijau sukses, kuning peringatan
  // ─────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF3DBE7B);
  static const Color successDark = Color(0xFF2A9A5C);
  static const Color warning = Color(0xFFF0A500);
  static const Color warningDark = Color(0xFFC48200);

  // ─────────────────────────────────────────────────────────────
  // [BARU V2] INTERACTIVE STATES & BORDERS
  // ─────────────────────────────────────────────────────────────
  static const Color divider = Color(0xFF3A4A62);
  static const Color border = Color(0xFF3A4A62);
  static const Color borderDefault = Color(0xFF3A4A62);
  static const Color borderActive = Color(0xFFC9A84C); // gold saat fokus
  static const Color borderFocus = Color(0xFFC9A84C);
  static const Color borderHover = Color(0xFF4A5A72);
  static const Color borderDisabled = Color(0xFF2A3040);

  // ─────────────────────────────────────────────────────────────
  // OVERLAY & SCRIMS
  // ─────────────────────────────────────────────────────────────
  static const Color overlay = Color(0x99000000);
  static const Color scrimLight = Color(0x40000000);
  static const Color scrimHeavy = Color(0xBF000000);
  static const Color shimmerBase = Color(0xFF2C3A52);
  static const Color shimmerHighlight = Color(0xFF3A4A62);

  // ─────────────────────────────────────────────────────────────
  // LEVEL SIMULASI (badge warna berbeda per level)
  // ─────────────────────────────────────────────────────────────
  static const Color levelEasy = Color(0xFF3DBE7B);    // Level 1 — Hijau
  static const Color levelMedium = Color(0xFFF0A500);  // Level 2 — Kuning
  static const Color levelHard = Color(0xFFD94040);    // Level 3-5 — Merah
  static const Color levelLocked = Color(0xFF6B6B6B);  // Segera hadir
}
