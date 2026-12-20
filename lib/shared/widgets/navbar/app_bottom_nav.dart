import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../toast.dart';

/// Fixed 4-tab mobile bottom navigation matching `Navbar.module.css`
/// (`<= 767px`: Dashboard, Kalender, Cloud, Kolaborasi).
class AppBottomNav extends ConsumerStatefulWidget {
  const AppBottomNav({super.key, required this.currentPath});

  final String currentPath;

  @override
  ConsumerState<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends ConsumerState<AppBottomNav> {
  @override
  void initState() {
    super.initState();
    AppToastOverlay.registerBottomNav();
  }

  @override
  void dispose() {
    AppToastOverlay.unregisterBottomNav();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // One menu item per main route. Calendar and Collaboration currently render
    // placeholder pages in `app_router.dart`.
    final tabs = [
      (
        route: AppRoutes.dashboard,
        label: t.navDashboard,
        icon: RemixIcons.home5Line,
        activeIcon: RemixIcons.home5Fill,
      ),
      (
        route: AppRoutes.calendar,
        label: t.navCalendar,
        icon: RemixIcons.calendarEventLine,
        activeIcon: RemixIcons.calendarEventFill,
      ),
      (
        route: AppRoutes.cloud,
        label: t.navCloud,
        icon: RemixIcons.cloudLine,
        activeIcon: RemixIcons.cloudFill,
      ),
      (
        route: AppRoutes.collaboration,
        label: t.navCollaboration,
        icon: RemixIcons.teamLine,
        activeIcon: RemixIcons.teamFill,
      ),
    ];

    return Container(
      constraints: BoxConstraints(
        minHeight: AppSpacing.bottomNavHeight + bottomInset,
      ),
      padding: EdgeInsets.fromLTRB(8, 6, 8, 6 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.lineStrong, width: 2),
        ),
        boxShadow: AppShadows.bottomNavShadow,
      ),
      child: Row(
        children: [
          for (final tab in tabs)
            Expanded(
              child: _BottomNavTile(
                label: tab.label,
                icon: tab.icon,
                activeIcon: tab.activeIcon,
                active: widget.currentPath.startsWith(tab.route),
                onTap: () => context.go(tab.route),
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomNavTile extends StatelessWidget {
  const _BottomNavTile({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.blue600 : AppColors.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.blue100 : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(active ? activeIcon : icon, size: 20, color: fg),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: fg,
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
            if (active)
              Positioned(
                bottom: -3,
                child: Container(
                  width: 24,
                  height: 3,
                  decoration: const BoxDecoration(
                    color: AppColors.sun400,
                    borderRadius: AppRadius.pillAll,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
