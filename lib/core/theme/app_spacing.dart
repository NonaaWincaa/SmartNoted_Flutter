import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Spacing, radius, border, motion, and hard-offset 3D shadow tokens
/// mirrored from `tokens.css`, `Button.module.css`, and `Card.module.css`.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Horizontal page padding for mobile viewports (360..412dp).
  static const double pagePadding = 16;
  static const double pagePaddingWide = 24;

  /// Safe bottom inset reserved above bottom navigation bar (from `index.css`).
  static const double bottomNavClearance = 80;
  static const double footerBottomClearance = 92;

  /// Shared height of `AppBottomNav` excluding safe-area bottom inset
  /// (2px top border + 6px top pad + 52px tile + 6px bottom pad = 66px).
  static const double bottomNavHeight = 66;

  /// Minimum interactive tap target per Navbar/Footer CSS (44x44).
  static const double minTapTarget = 44;

  /// Max desktop-style content container width.
  static const double containerMax = 1120;

  /// Top bar height on mobile (`<= 767px` in `Navbar.module.css`).
  static const double topBarHeightMobile = 64;
  static const double topBarHeightDesktop = 68;
}

class AppRadius {
  AppRadius._();

  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

class AppBorders {
  AppBorders._();

  static const double width = 2.0;

  static const Border card = Border.fromBorderSide(
    BorderSide(color: AppColors.line, width: width),
  );

  static const Border cardStrong = Border.fromBorderSide(
    BorderSide(color: AppColors.lineStrong, width: width),
  );

  static const Border button = Border.fromBorderSide(
    BorderSide(color: AppColors.navy900, width: width),
  );

  static const Border buttonDisabled = Border.fromBorderSide(
    BorderSide(color: AppColors.lineStrong, width: width),
  );
}

class AppShadows {
  AppShadows._();

  /// Hard 3D shadow with zero blur (`--shadow-3d: 0 4px 0 var(--line-strong)`).
  static const List<BoxShadow> card3d = [
    BoxShadow(
      color: AppColors.lineStrong,
      offset: Offset(0, 4),
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];

  /// Hover/elevated card shadow (`0 8px 0 var(--line-strong)`).
  static const List<BoxShadow> card3dHover = [
    BoxShadow(
      color: AppColors.lineStrong,
      offset: Offset(0, 8),
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];

  /// Pressed card / compact hard shadow (`0 1px 0 var(--line-strong)`).
  static const List<BoxShadow> card3dActive = [
    BoxShadow(
      color: AppColors.lineStrong,
      offset: Offset(0, 1),
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> hardOffset(Color color, [double y = 4]) => [
        BoxShadow(
          color: color,
          offset: Offset(0, y),
          blurRadius: 0,
          spreadRadius: 0,
        ),
      ];

  /// Subtle sticky header bottom shadow from `Navbar.module.css`.
  static const List<BoxShadow> headerShadow = [
    BoxShadow(
      color: Color(0x0F0F1E5C), // rgba(15, 30, 92, 0.06)
      offset: Offset(0, 3),
      blurRadius: 0,
    ),
  ];

  /// Soft dialog shadow matching `ConfirmDialog.module.css`.
  static const List<BoxShadow> dialogShadow = [
    BoxShadow(
      color: Color(0x3D0B1B4D), // rgba(11, 27, 77, 0.24)
      offset: Offset(0, 24),
      blurRadius: 48,
      spreadRadius: -16,
    ),
  ];

  /// Soft toast shadow matching `design-system.css` (`--ds-shadow-md`).
  static const List<BoxShadow> toastShadow = [
    BoxShadow(
      color: Color(0x1F000000),
      offset: Offset(0, 4),
      blurRadius: 14,
    ),
  ];

  /// Subtle upward shadow for mobile bottom navigation bar.
  static const List<BoxShadow> bottomNavShadow = [
    BoxShadow(
      color: Color(0x140F1E5C), // rgba(15, 30, 92, 0.08)
      offset: Offset(0, -4),
      blurRadius: 16,
    ),
  ];

  /// Soft left-edge shadow for the auth slide-over panel.
  static const List<BoxShadow> authDrawerShadow = [
    BoxShadow(
      color: Color(0x140F1E5C),
      offset: Offset(-10, 0),
      blurRadius: 30,
    ),
  ];
}

class AppMotion {
  AppMotion._();

  /// Mirrors `--transition: 200ms cubic-bezier(.2, .8, .2, 1)`.
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Curve easeOutSnappy = Cubic(0.2, 0.8, 0.2, 1.0);
}
