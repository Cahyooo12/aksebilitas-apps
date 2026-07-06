import 'package:flutter/widgets.dart';

/// AppMotion — Konstanta durasi dan kurva animasi GEMPAVOX.
///
/// Prinsip:
///   • Semua animasi HARUS respek `MediaQuery.disableAnimations` (WCAG 2.3.3 AAA)
///   • Gunakan [adaptive] untuk otomatis skip animasi jika pengguna memintanya
///   • Duration sistem: instant → fast → normal → slow → verySlow
abstract final class AppMotion {
  // ─────────────────────────────────────────────────────────────
  // DURASI
  // ─────────────────────────────────────────────────────────────
  static const Duration instant  = Duration(milliseconds: 50);
  static const Duration fast     = Duration(milliseconds: 150);
  static const Duration normal   = Duration(milliseconds: 300);
  static const Duration slow     = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);

  // ─────────────────────────────────────────────────────────────
  // CURVES
  // ─────────────────────────────────────────────────────────────

  /// Untuk elemen yang masuk ke layar.
  static const Curve enter    = Curves.easeOut;

  /// Untuk elemen yang keluar dari layar.
  static const Curve exit     = Curves.easeIn;

  /// Untuk transisi yang perlu terasa mulus.
  static const Curve standard = Curves.easeInOutCubic;

  /// Untuk animasi yang butuh rasa "spring" (celebration, unlock).
  static const Curve spring   = Curves.elasticOut;

  /// Untuk emphasis (scale up CTA, attention-grabbing).
  static const Curve emphasis = Curves.easeInOutBack;

  // ─────────────────────────────────────────────────────────────
  // ADAPTIVE — respek OS reduce-motion
  // ─────────────────────────────────────────────────────────────

  /// Kembalikan durasi [d] atau [Duration.zero] jika OS meminta reduce motion.
  static Duration adaptive(BuildContext context, Duration d) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    return disableAnimations ? Duration.zero : d;
  }

  /// Kembalikan curve [c] atau [Curves.linear] jika OS meminta reduce motion.
  static Curve adaptiveCurve(BuildContext context, Curve c) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    return disableAnimations ? Curves.linear : c;
  }
}
