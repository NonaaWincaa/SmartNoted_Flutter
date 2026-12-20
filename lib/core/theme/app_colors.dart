import 'package:flutter/material.dart';

/// Color tokens mirrored directly from `frontend/src/styles/tokens.css`
/// and legacy/component fallback colors where used in CSS modules.
class AppColors {
  AppColors._();

  // Brand Colors
  static const Color blue600 = Color(0xFF1D4ED8);
  static const Color blue500 = Color(0xFF3B6BF0);
  static const Color blue100 = Color(0xFFE3EBFF);
  static const Color blueIce = Color(0xFFF0F5FF);
  static const Color navy900 = Color(0xFF0F1E5C);
  static const Color navy800 = Color(0xFF14235F);
  static const Color navyDeep = Color(0xFF0A1440);

  // Accent Colors
  static const Color sun400 = Color(0xFFF5A524);
  static const Color sunSoft = Color(0xFFFFF0C8);
  static const Color sunBlob = Color(0xFFFFE8B3);
  static const Color sunTint = Color(0xFFFDE7B8);
  static const Color sunInk = Color(0xFF92400E);
  static const Color amberNotifInk = Color(0xFF8A5100);
  static const Color amberNotifSoft = Color(0xFFFEF3DC);

  static const Color mint500 = Color(0xFF12B886);
  static const Color mintSoft = Color(0xFFD3F2E5);
  static const Color mintBlob = Color(0xFFC7EFE0);
  static const Color mintDark = Color(0xFF1F7A52);
  static const Color mintNotifSoft = Color(0xFFE3F5ED);
  static const Color mintNotifInk = Color(0xFF16653E);

  static const Color coral500 = Color(0xFFFF6B57);
  static const Color coralSoft = Color(0xFFFFE9E4);
  static const Color coralNotifSoft = Color(0xFFFFF0ED);
  static const Color coralNotifInk = Color(0xFFB92B1B);
  static const Color dangerDark = Color(0xFFC92A2A);
  static const Color dangerButton = Color(0xFFDC2626);
  static const Color dangerHover = Color(0xFFA61E1E);
  static const Color dangerTint = Color(0xFFFFF5F5);

  static const Color violet500 = Color(0xFF7C5CFF);
  static const Color violetSoft = Color(0xFFE9E2FF);
  static const Color violetBlob = Color(0xFFDFD5FF);

  // Neutral Colors
  static const Color bg = Color(0xFFEEF3FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceRead = Color(0xFFF8FAFF);
  static const Color line = Color(0xFFDDE5F5);
  static const Color lineStrong = Color(0xFFBDC9E1);
  static const Color muted = Color(0xFF4A5A8A);
  static const Color systemInk = Color(0xFF3B4B75);
  static const Color systemSoft = Color(0xFFF1F4FB);

  // Per-Page Backgrounds
  static const Color bgDashboard = Color(0xFFEEF3FF);
  static const Color bgCalendar = Color(0xFFEEF3FF);
  static const Color bgCalendarBlob = Color(0xFFFFE9E4);
  static const Color bgCloud = Color(0xFFFFF7E6);
  static const Color bgCollab = Color(0xFFE6F7F0);
  static const Color bgProfile = Color(0xFFF2EFFF);
  static const Color bgAdmin = Color(0xFFF1F4FB);

  static const Color dashboardBlob = Color(0xFFD6E3FF);
  static const Color adminSoft = Color(0xFFE1E7F5);
  static const Color adminBlob = Color(0xFFD8E0F2);

  // Design-system Toast & Semantic Colors
  static const Color toastSuccess = Color(0xFF16A34A);
  static const Color toastError = Color(0xFFDC2626);
  static const Color toastInfo = Color(0xFF2563EB);

  // Overlays & Backdrops
  static const Color modalBackdrop = Color(0x6B0B1B4D); // rgba(11, 27, 77, 0.42)
  static const Color drawerBackdrop = Color(0x470B1B4D); // rgba(11, 27, 77, 0.28)
  static const Color authOverlayBackdrop = Color(0x4D0F1E5C); // rgba(15, 30, 92, 0.30)
  static const Color footerBadgeBg = Color(0xA6050A20); // rgba(5, 10, 32, 0.65)
  static const Color footerDivider = Color(0x2EFFFFFF); // rgba(255, 255, 255, 0.18)
  static const Color footerCircleBg = Color(0x1FFFFFFF); // rgba(255, 255, 255, 0.12)
  static const Color footerCircleBorder = Color(0x38FFFFFF); // rgba(255, 255, 255, 0.22)

  // Feature-card pastels & file-type semantic tints (moved from pages unchanged)
  static const Color featureBlueBg = Color(0xFFF4F7FF);
  static const Color featureYellowBg = Color(0xFFFFF9EE);
  static const Color featureYellowIconBg = Color(0xFFFFF4E3);
  static const Color featureMintBg = Color(0xFFF0FCF7);
  static const Color featureMintIconBg = Color(0xFFE3FFF5);
  static const Color featureMintTagBg = Color(0xFFD7F7EA);
  static const Color featureMintTagFg = Color(0xFF0B6E4F);
  static const Color featureVioletBg = Color(0xFFF7F4FF);
  static const Color featureVioletIconBg = Color(0xFFF3EFFF);
  static const Color featureVioletTagBg = Color(0xFFEAE4FF);
  static const Color featureVioletTagFg = Color(0xFF4D2EC9);

  static const Color alertSuccessBg = Color(0xFFEEFFF8);
  static const Color alertErrorBg = Color(0xFFFFF0EE);
  static const Color kpiSunEnd = Color(0xFFD97706);

  static const Color filePdfBg = Color(0xFFFEE2E2);
  static const Color filePdfFg = Color(0xFFDC2626);
  static const Color fileDocBg = Color(0xFFDBEAFE);
  static const Color fileDocFg = Color(0xFF2563EB);
  static const Color fileSheetBg = Color(0xFFD1FAE5);
  static const Color fileSheetFg = Color(0xFF059669);
  static const Color fileImageBg = Color(0xFFE8FBF3);
  static const Color fileMediaBg = Color(0xFFFEF3C7);
  static const Color fileMediaFg = Color(0xFFD97706);
}

/// Identifies the visual theme preset applied via `data-page` in React.
enum PageThemeKey {
  dashboard,
  calendar,
  cloud,
  collab,
  profile,
  admin,
}

/// Page-specific palette resolved from `tokens.css`.
@immutable
class PagePalette extends ThemeExtension<PagePalette> {
  const PagePalette({
    required this.key,
    required this.background,
    required this.accent,
    required this.accentSoft,
    required this.accentBlob,
  });

  final PageThemeKey key;
  final Color background;
  final Color accent;
  final Color accentSoft;
  final Color accentBlob;

  static const PagePalette dashboard = PagePalette(
    key: PageThemeKey.dashboard,
    background: AppColors.bgDashboard,
    accent: AppColors.blue600,
    accentSoft: AppColors.blue100,
    accentBlob: AppColors.dashboardBlob,
  );

  static const PagePalette calendar = PagePalette(
    key: PageThemeKey.calendar,
    background: AppColors.bgCalendar,
    accent: AppColors.coral500,
    accentSoft: AppColors.coralSoft,
    accentBlob: AppColors.bgCalendarBlob,
  );

  static const PagePalette cloud = PagePalette(
    key: PageThemeKey.cloud,
    background: AppColors.bgCloud,
    accent: AppColors.sun400,
    accentSoft: AppColors.sunSoft,
    accentBlob: AppColors.sunBlob,
  );

  static const PagePalette collab = PagePalette(
    key: PageThemeKey.collab,
    background: AppColors.bgCollab,
    accent: AppColors.mint500,
    accentSoft: AppColors.mintSoft,
    accentBlob: AppColors.mintBlob,
  );

  static const PagePalette profile = PagePalette(
    key: PageThemeKey.profile,
    background: AppColors.bgProfile,
    accent: AppColors.violet500,
    accentSoft: AppColors.violetSoft,
    accentBlob: AppColors.violetBlob,
  );

  static const PagePalette admin = PagePalette(
    key: PageThemeKey.admin,
    background: AppColors.bgAdmin,
    accent: AppColors.navy800,
    accentSoft: AppColors.adminSoft,
    accentBlob: AppColors.adminBlob,
  );

  static PagePalette forKey(PageThemeKey key) => switch (key) {
        PageThemeKey.dashboard => dashboard,
        PageThemeKey.calendar => calendar,
        PageThemeKey.cloud => cloud,
        PageThemeKey.collab => collab,
        PageThemeKey.profile => profile,
        PageThemeKey.admin => admin,
      };

  static PageThemeKey keyForPath(String path) {
    if (path.startsWith('/calendar')) return PageThemeKey.calendar;
    if (path.startsWith('/cloud')) return PageThemeKey.cloud;
    if (path.startsWith('/collaboration')) return PageThemeKey.collab;
    if (path.startsWith('/profile')) return PageThemeKey.profile;
    if (path.startsWith('/admin')) return PageThemeKey.admin;
    return PageThemeKey.dashboard;
  }

  @override
  PagePalette copyWith({
    PageThemeKey? key,
    Color? background,
    Color? accent,
    Color? accentSoft,
    Color? accentBlob,
  }) {
    return PagePalette(
      key: key ?? this.key,
      background: background ?? this.background,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentBlob: accentBlob ?? this.accentBlob,
    );
  }

  @override
  PagePalette lerp(ThemeExtension<PagePalette>? other, double t) {
    if (other is! PagePalette) return this;
    return PagePalette(
      key: t < 0.5 ? key : other.key,
      background: Color.lerp(background, other.background, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentBlob: Color.lerp(accentBlob, other.accentBlob, t)!,
    );
  }
}
