import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography styles derived from `tokens.css`:
/// - Display: `Baloo 2` (700, 800)
/// - Sans/Body: `Plus Jakarta Sans` (400..700), base 15px, line-height 1.5
///
/// Note: `Schibsted Grotesk` appears in CSS only as a fallback behind
/// `var(--sn-font-display)` (which resolves to `Baloo 2`), and `Public Sans`
/// is loaded in `index.html` without any CSS usage. Only Baloo 2 and Plus
/// Jakarta Sans are bundled in `assets/fonts/`.
class AppTextStyles {
  AppTextStyles._();

  static const String displayFont = 'Baloo 2';
  static const String sansFont = 'Plus Jakarta Sans';

  // Display headings (Baloo 2, weight 800, line-height 1.2)
  static const TextStyle displayLg = TextStyle(
    fontFamily: displayFont,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: AppColors.navy900,
  );

  static const TextStyle displayMd = TextStyle(
    fontFamily: displayFont,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AppColors.navy900,
  );

  static const TextStyle displaySm = TextStyle(
    fontFamily: displayFont,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AppColors.navy900,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: displayFont,
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: AppColors.navy900,
  );

  static const TextStyle navLabel = TextStyle(
    fontFamily: displayFont,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.muted,
  );

  // Body & UI text (Plus Jakarta Sans)
  static const TextStyle body = TextStyle(
    fontFamily: sansFont,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.navy900,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: sansFont,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.5,
    color: AppColors.navy900,
  );

  static const TextStyle bodySemiBold = TextStyle(
    fontFamily: sansFont,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.5,
    color: AppColors.navy900,
  );

  static const TextStyle bodyBold = TextStyle(
    fontFamily: sansFont,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.5,
    color: AppColors.navy900,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontFamily: sansFont,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.muted,
  );

  static const TextStyle label = TextStyle(
    fontFamily: sansFont,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: AppColors.navy900,
  );

  static const TextStyle small = TextStyle(
    fontFamily: sansFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.muted,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: sansFont,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.muted,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: sansFont,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.navy900,
  );

  static const TextStyle brandWordmark = TextStyle(
    fontFamily: displayFont,
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.36, // -0.02em at 18px
    color: AppColors.navy900,
  );
}
