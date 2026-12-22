import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_language.dart';
import '../../core/l10n/app_translations.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/notifications/presentation/notifications_controller.dart';
import 'app_brand.dart';
import 'navbar/navbar_menus.dart';
import 'navbar/notification_sheet.dart';

export 'navbar/app_bottom_nav.dart';

/// Top sticky navigation bar mirroring `Navbar.jsx` on mobile (`<= 767px`) and
/// desktop (`>= 768px`).
class AppTopNavbar extends ConsumerWidget {
  const AppTopNavbar({super.key, required this.currentPath});

  final String currentPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final t = AppStrings.of(lang);
    final auth = ref.watch(authControllerProvider);
    final notifState = ref.watch(notificationsProvider);
    final user = auth.user;
    final homePath = user?.isAdmin == true
        ? AppRoutes.admin
        : AppRoutes.dashboard;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 600;
    final isDesktop = screenWidth >= 900;

    final navItems = <(String route, String label)>[
      (AppRoutes.dashboard, t.navDashboard),
      (AppRoutes.calendar, t.navCalendar),
      (AppRoutes.cloud, t.navCloud),
      (AppRoutes.collaboration, t.navCollaboration),
      if (user?.isAdmin == true) (AppRoutes.admin, t.navAdmin),
    ];

    final menu = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in navItems) ...[
          _DesktopNavLink(
            label: item.$2,
            active: currentPath.startsWith(item.$1),
            onTap: () => context.go(item.$1),
          ),
          const SizedBox(width: 6),
        ],
      ],
    );

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.lineStrong, width: 2),
        ),
        boxShadow: AppShadows.headerShadow,
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: isDesktop ? 72 : AppSpacing.topBarHeightMobile,
          child: isMobile
              ? Padding(
                  padding: const EdgeInsets.only(left: 12, right: 6),
                  child: Row(
                    children: [
                      Flexible(
                        child: AppBrand(onTap: () => context.go(homePath)),
                      ),
                      const Spacer(),
                      _UtilIconButton(
                        icon: RemixIcons.translate2,
                        tooltip: t.isEn ? 'Select Language' : 'Pilih Bahasa',
                        onTap: () => showNavbarLanguageMenu(context, ref, lang),
                      ),
                      const SizedBox(width: 2),
                      _UtilIconButton(
                        icon: RemixIcons.notification3Line,
                        tooltip: t.notifHeading,
                        badgeCount: notifState.totalUnreadCount,
                        onTap: () {
                          ref
                              .read(notificationsProvider.notifier)
                              .fetch(page: 1);
                          showNotificationSheet(context);
                        },
                      ),
                      const SizedBox(width: 2),
                      _UtilIconButton(
                        icon: RemixIcons.user3Line,
                        tooltip: t.navProfile,
                        isProfile: true,
                        isActive: currentPath.startsWith(AppRoutes.profile),
                        onTap: () => showNavbarProfileMenu(
                          context,
                          ref,
                          currentPath: currentPath,
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: EdgeInsets.only(
                    left: isDesktop ? 24 : 12,
                    right: isDesktop ? 20 : 6,
                  ),
                  child: Row(
                    children: [
                      IntrinsicWidth(
                        child: AppBrand(onTap: () => context.go(homePath)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: menu,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _UtilIconButton(
                        icon: RemixIcons.translate2,
                        tooltip: t.isEn ? 'Select Language' : 'Pilih Bahasa',
                        onTap: () => showNavbarLanguageMenu(context, ref, lang),
                      ),
                      const SizedBox(width: 2),
                      _UtilIconButton(
                        icon: RemixIcons.notification3Line,
                        tooltip: t.notifHeading,
                        badgeCount: notifState.totalUnreadCount,
                        onTap: () {
                          ref
                              .read(notificationsProvider.notifier)
                              .fetch(page: 1);
                          showNotificationSheet(context);
                        },
                      ),
                      const SizedBox(width: 2),
                      _UtilIconButton(
                        icon: RemixIcons.user3Line,
                        tooltip: t.navProfile,
                        isProfile: true,
                        isActive: currentPath.startsWith(AppRoutes.profile),
                        onTap: () => showNavbarProfileMenu(
                          context,
                          ref,
                          currentPath: currentPath,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _DesktopNavLink extends StatelessWidget {
  const _DesktopNavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.blue100 : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: active
              ? Border.all(color: AppColors.lineStrong, width: 2)
              : null,
        ),
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: active ? AppColors.blue600 : AppColors.navy900,
            fontSize: 14.5,
          ),
        ),
      ),
    );
  }
}

class _UtilIconButton extends StatelessWidget {
  const _UtilIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isProfile = false,
    this.isActive = false,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isProfile;
  final bool isActive;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final bg = isProfile
        ? (isActive ? AppColors.blue100 : AppColors.blueIce)
        : Colors.transparent;
    final fg = isProfile ? AppColors.navy900 : AppColors.muted;
    final border = isProfile && isActive
        ? Border.all(color: AppColors.lineStrong, width: 2)
        : null;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: isProfile ? 38 : 42,
                height: isProfile ? 38 : 42,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: border,
                ),
                child: Icon(icon, size: 20, color: fg),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: 3,
                  right: 2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppColors.coral500,
                      borderRadius: AppRadius.pillAll,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      badgeCount > 99 ? '99+' : '$badgeCount',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.navy900,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
