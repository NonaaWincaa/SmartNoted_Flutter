import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Builds the global Material 3 theme anchored to Smart Noted's CSS tokens.
/// Components should prefer [AppButton], [AppCard], and [AppColors] /
/// [PagePalette] rather than Material elevation.
class AppTheme {
  AppTheme._();

  static ThemeData build({PageThemeKey page = PageThemeKey.dashboard}) {
    final palette = PagePalette.forKey(page);

    final colorScheme = ColorScheme.light(
      primary: palette.accent,
      onPrimary: AppColors.surface,
      primaryContainer: palette.accentSoft,
      onPrimaryContainer: AppColors.navy900,
      secondary: AppColors.sun400,
      onSecondary: AppColors.navy900,
      secondaryContainer: AppColors.sunSoft,
      onSecondaryContainer: AppColors.sunInk,
      tertiary: AppColors.mint500,
      onTertiary: AppColors.surface,
      error: AppColors.coral500,
      onError: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.navy900,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.line,
      outlineVariant: AppColors.lineStrong,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      fontFamily: AppTextStyles.sansFont,
      extensions: [palette],
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.displayLg,
        displayMedium: AppTextStyles.displayMd,
        displaySmall: AppTextStyles.displaySm,
        headlineMedium: AppTextStyles.displaySm,
        headlineSmall: AppTextStyles.cardTitle,
        titleLarge: AppTextStyles.cardTitle,
        titleMedium: AppTextStyles.bodyBold,
        titleSmall: AppTextStyles.label,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.small,
        labelLarge: AppTextStyles.label,
        labelMedium: AppTextStyles.caption,
        labelSmall: AppTextStyles.badge,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.navy900,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: AppTextStyles.cardTitle,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
        errorStyle: AppTextStyles.caption.copyWith(color: AppColors.dangerDark),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(color: AppColors.lineStrong, width: 1.5),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(color: AppColors.lineStrong, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(color: palette.accent, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(color: AppColors.coral500, width: 2),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(color: AppColors.dangerDark, width: 2),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: const BorderSide(color: AppColors.lineStrong, width: 2),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: AppColors.line, width: 1),
        ),
      ),
      splashFactory: NoSplash.splashFactory,
    );
  }
}

/// Convenience accessor for the active [PagePalette].
extension PagePaletteBuildContext on BuildContext {
  PagePalette get pagePalette =>
      Theme.of(this).extension<PagePalette>() ?? PagePalette.dashboard;
}
