import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

/// AppTheme GEMPAVOX — PRD Bagian 8.
///
/// Menyediakan [light()] dan [dark()].
/// Default: dark (kontras tinggi, mengutamakan kenyamanan low-vision).
/// Light mode tersedia untuk preferensi pengguna (toggle di SettingsScreen).
abstract final class AppTheme {
  // ─────────────────────────────────────────────────────────────
  // DARK THEME (default — PRD 8.1)
  // ─────────────────────────────────────────────────────────────
  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: AppColors.secondary,       // gold sebagai aksen utama
        onPrimary: AppColors.textOnSecondary,
        primaryContainer: AppColors.secondaryDark,
        onPrimaryContainer: AppColors.textPrimary,
        secondary: AppColors.tertiary,
        onSecondary: AppColors.textPrimary,
        secondaryContainer: AppColors.tertiaryDark,
        onSecondaryContainer: AppColors.textPrimary,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.textPrimary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        surfaceContainerHighest: AppColors.surfaceVariant,
        error: AppColors.error,
        onError: AppColors.textPrimary,
        outline: AppColors.border,
        outlineVariant: AppColors.divider,
        scrim: AppColors.overlay,
      ),
      scaffoldBackgroundColor: AppColors.primary,
      textTheme: _buildTextTheme(),
      appBarTheme: _buildAppBarTheme(),
      elevatedButtonTheme: _buildElevatedButtonTheme(),
      outlinedButtonTheme: _buildOutlinedButtonTheme(),
      textButtonTheme: _buildTextButtonTheme(),
      cardTheme: _buildCardTheme(),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(
        color: AppColors.textPrimary,
        size: AppDimens.iconMd,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.secondary,
        linearTrackColor: AppColors.surfaceVariant,
        linearMinHeight: AppDimens.progressBarHeight,
      ),
      snackBarTheme: _buildSnackBarTheme(),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimens.radiusXl),
          ),
        ),
      ),
      chipTheme: _buildChipTheme(),
      focusColor: AppColors.borderActive.withValues(alpha: 0.3),
      highlightColor: AppColors.secondary.withValues(alpha: 0.12),
      splashColor: AppColors.secondary.withValues(alpha: 0.08),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // LIGHT THEME (opsional, toggle di Settings)
  // ─────────────────────────────────────────────────────────────
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.light(
        primary: AppColors.primaryDark,
        onPrimary: AppColors.textPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.textOnSecondary,
        surface: const Color(0xFFF5F2EC),
        onSurface: const Color(0xFF1A2332),
        error: AppColors.error,
        onError: Colors.white,
        outline: const Color(0xFFBBB8B0),
      ),
      scaffoldBackgroundColor: const Color(0xFFF0EDE6),
      textTheme: _buildTextTheme(isDark: false),
      appBarTheme: _buildAppBarTheme(isDark: false),
      elevatedButtonTheme: _buildElevatedButtonTheme(),
      outlinedButtonTheme: _buildOutlinedButtonTheme(isDark: false),
      cardTheme: _buildCardTheme(isDark: false),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // PRIVATE BUILDERS
  // ─────────────────────────────────────────────────────────────
  static TextTheme _buildTextTheme({bool isDark = true}) {
    final textColor = isDark ? AppColors.textPrimary : AppColors.primary;
    final bodyColor = isDark ? AppColors.textSecondary : const Color(0xFF4A4A4A);
    return TextTheme(
      displayLarge: AppTextStyles.displayLarge.copyWith(color: textColor),
      displayMedium: AppTextStyles.displayMedium.copyWith(color: textColor),
      displaySmall: AppTextStyles.headlineLarge.copyWith(color: textColor),
      headlineLarge: AppTextStyles.headlineLarge.copyWith(color: textColor),
      headlineMedium: AppTextStyles.headlineMedium.copyWith(color: textColor),
      headlineSmall: AppTextStyles.headlineSmall.copyWith(color: textColor),
      titleLarge: AppTextStyles.titleLarge.copyWith(color: textColor),
      titleMedium: AppTextStyles.titleMedium.copyWith(color: textColor),
      titleSmall: AppTextStyles.titleSmall.copyWith(color: textColor),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(color: textColor),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(color: bodyColor),
      bodySmall: AppTextStyles.bodySmall.copyWith(color: bodyColor),
      labelLarge: AppTextStyles.labelLarge.copyWith(color: textColor),
      labelMedium: AppTextStyles.labelMedium.copyWith(color: textColor),
      labelSmall: AppTextStyles.caption.copyWith(color: bodyColor),
    );
  }

  static AppBarTheme _buildAppBarTheme({bool isDark = true}) {
    return AppBarTheme(
      backgroundColor: isDark ? AppColors.primaryDark : AppColors.primary,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: false,
      toolbarHeight: AppDimens.appBarHeight,
      titleTextStyle: AppTextStyles.headlineMedium,
      iconTheme: const IconThemeData(
        color: AppColors.textPrimary,
        size: AppDimens.appBarIconSize,
      ),
    );
  }

  static ElevatedButtonThemeData _buildElevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.textOnSecondary,
        minimumSize: const Size.fromHeight(AppDimens.touchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spaceLg,
          vertical: AppDimens.spaceMd,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        ),
        textStyle: AppTextStyles.buttonLarge,
        elevation: 0,
      ),
    );
  }

  static OutlinedButtonThemeData _buildOutlinedButtonTheme({bool isDark = true}) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: isDark ? AppColors.secondary : AppColors.primaryDark,
        minimumSize: const Size.fromHeight(AppDimens.touchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spaceLg,
          vertical: AppDimens.spaceMd,
        ),
        side: BorderSide(
          color: isDark ? AppColors.secondary : AppColors.primaryDark,
          width: 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        ),
        textStyle: AppTextStyles.buttonLarge.copyWith(
          color: isDark ? AppColors.secondary : AppColors.primaryDark,
        ),
      ),
    );
  }

  static TextButtonThemeData _buildTextButtonTheme() {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.secondary,
        minimumSize: const Size(AppDimens.touchTargetSmall, AppDimens.touchTargetSmall),
        textStyle: AppTextStyles.titleMedium.copyWith(color: AppColors.secondary),
      ),
    );
  }

  static CardThemeData _buildCardTheme({bool isDark = true}) {
    return CardThemeData(
      color: isDark ? AppColors.surface : Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: AppDimens.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        side: BorderSide(
          color: isDark ? AppColors.border : const Color(0xFFDDDAD3),
          width: 1.5,
        ),
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: 0,
        vertical: AppDimens.spaceXs,
      ),
    );
  }

  static SnackBarThemeData _buildSnackBarTheme() {
    return SnackBarThemeData(
      backgroundColor: AppColors.surfaceVariant,
      contentTextStyle: AppTextStyles.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      behavior: SnackBarBehavior.floating,
    );
  }

  static ChipThemeData _buildChipTheme() {
    return ChipThemeData(
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.secondary.withValues(alpha: 0.2),
      labelStyle: AppTextStyles.labelMedium,
      side: const BorderSide(color: AppColors.border, width: 1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spaceMd,
        vertical: AppDimens.spaceXs,
      ),
    );
  }
}
