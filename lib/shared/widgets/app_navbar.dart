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
import '../../features/notifications/domain/notification_model.dart';
import '../../features/notifications/presentation/notifications_controller.dart';
import 'app_badge.dart';
import 'app_brand.dart';
import 'app_button.dart';
import 'confirm_dialog.dart';
import 'noti_mascot.dart';
import 'toast.dart';

/// Top sticky navigation bar mirroring `Navbar.jsx` on mobile (`<= 767px`):
/// - Brand mark on the left
/// - Language toggle (`ID`/`EN`), notification bell with coral unread badge,
///   and profile menu button (includes "Panel Admin" only when `user.isAdmin`)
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
    final homePath = user?.isAdmin == true ? AppRoutes.admin : AppRoutes.dashboard;
    final isWide = MediaQuery.sizeOf(context).width >= 768;
    final isDashboard = currentPath == AppRoutes.dashboard ||
        currentPath == '${AppRoutes.dashboard}/';

    final navItems = <(String route, String label)>[
      (AppRoutes.dashboard, t.navDashboard),
      (AppRoutes.calendar, t.navCalendar),
      (AppRoutes.cloud, t.navCloud),
      (AppRoutes.collaboration, t.navCollaboration),
      if (user?.isAdmin == true) (AppRoutes.admin, t.navAdmin),
    ];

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
          height: isWide ? 72 : AppSpacing.topBarHeightMobile,
          child: Padding(
            padding: EdgeInsets.only(left: isWide ? 24 : 16, right: isWide ? 20 : 10),
            child: Row(
              children: [
                Flexible(
                  child: AppBrand(
                    onTap: () => context.go(homePath),
                  ),
                ),
                if (isWide && !isDashboard) ...[
                  const Spacer(),
                  for (final item in navItems) ...[
                    _DesktopNavLink(
                      label: item.$2,
                      active: currentPath.startsWith(item.$1),
                      onTap: () => context.go(item.$1),
                    ),
                    const SizedBox(width: 6),
                  ],
                  const Spacer(),
                ] else
                  const Spacer(),
                // Language selector
                _UtilIconButton(
                  icon: RemixIcons.translate2,
                  tooltip: t.isEn ? 'Select Language' : 'Pilih Bahasa',
                  onTap: () => _showLanguageMenu(context, ref, lang),
                ),
                const SizedBox(width: 2),
                // Notification bell with unread coral badge
                _UtilIconButton(
                  icon: RemixIcons.notification3Line,
                  tooltip: t.notifHeading,
                  badgeCount: notifState.totalUnreadCount,
                  onTap: () {
                    ref.read(notificationsProvider.notifier).fetch(page: 1);
                    _showNotificationSheet(context);
                  },
                ),
                const SizedBox(width: 2),
                // Profile menu button
                _UtilIconButton(
                  icon: RemixIcons.user3Line,
                  tooltip: t.navProfile,
                  isProfile: true,
                  isActive: currentPath.startsWith(AppRoutes.profile),
                  onTap: () => _showProfileMenu(context, ref),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageMenu(
    BuildContext context,
    WidgetRef ref,
    AppLanguage current,
  ) {
    final t = AppStrings.of(current);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.lineStrong, width: 2),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: Text(
                  t.isEn ? 'Select Language' : 'Pilih Bahasa',
                  style: AppTextStyles.cardTitle,
                ),
              ),
              const Divider(height: 1),
              for (final opt in AppLanguage.values)
                ListTile(
                  leading: Text(
                    opt == AppLanguage.id ? '🇮🇩' : '🇬🇧',
                    style: const TextStyle(fontSize: 20),
                  ),
                  title: Text(
                    opt.label,
                    style: AppTextStyles.bodySemiBold.copyWith(
                      color: AppColors.navy900,
                    ),
                  ),
                  trailing: current == opt
                      ? const Icon(
                          RemixIcons.checkLine,
                          color: AppColors.blue600,
                        )
                      : null,
                  onTap: () {
                    ref.read(languageProvider.notifier).setLanguage(opt);
                    Navigator.of(sheetCtx).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _NotificationSheet(),
    );
  }

  void _showProfileMenu(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.read(languageProvider));
    final user = ref.read(authControllerProvider).user;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.lineStrong, width: 2),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.violet500,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.navy900, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user?.initials ?? 'SN',
                      style: AppTextStyles.cardTitle.copyWith(
                        color: AppColors.surface,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Smart Noted',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyBold,
                        ),
                        if (user?.email.isNotEmpty == true)
                          Text(
                            user!.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                      ],
                    ),
                  ),
                  if (user?.isAdmin == true)
                    const AppBadge(
                      label: 'Admin',
                      backgroundColor: AppColors.adminSoft,
                      textColor: AppColors.navy800,
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(
                RemixIcons.user3Line,
                color: AppColors.navy900,
              ),
              title: Text(t.navProfile, style: AppTextStyles.bodySemiBold),
              trailing: currentPath.startsWith(AppRoutes.profile)
                  ? const AppBadge(label: 'Aktif')
                  : null,
              onTap: () {
                Navigator.of(sheetCtx).pop();
                context.go(AppRoutes.profile);
              },
            ),
            if (user?.isAdmin == true)
              ListTile(
                leading: const Icon(
                  RemixIcons.shieldStarLine,
                  color: AppColors.navy800,
                ),
                title: Text(t.navAdmin, style: AppTextStyles.bodySemiBold),
                trailing: currentPath.startsWith(AppRoutes.admin)
                    ? const AppBadge(
                        label: 'Aktif',
                        backgroundColor: AppColors.adminSoft,
                        textColor: AppColors.navy800,
                      )
                    : null,
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  context.go(AppRoutes.admin);
                },
              ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(
                RemixIcons.logoutBoxRLine,
                color: AppColors.dangerDark,
              ),
              title: Text(
                t.navLogout,
                style: AppTextStyles.bodySemiBold.copyWith(
                  color: AppColors.dangerDark,
                ),
              ),
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                final confirmed = await ConfirmDialog.show(
                  context,
                  title: t.isEn ? 'Log Out' : 'Keluar dari Akun',
                  message: t.isEn
                      ? 'Are you sure you want to log out from Smart Noted?'
                      : 'Apakah Anda yakin ingin keluar dari akun Smart Noted?',
                  confirmLabel: t.navLogout,
                  icon: RemixIcons.logoutBoxRLine,
                  tone: ConfirmDialogTone.danger,
                );
                if (confirmed) {
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) {
                    context.go(AppRoutes.home);
                  }
                }
              },
            ),
            const SizedBox(height: 6),
          ],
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
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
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

/// Bottom sheet displaying merged notifications from `/api/notifications` and
/// `/api/dashboard-summary` system notices.
class _NotificationSheet extends ConsumerWidget {
  const _NotificationSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final state = ref.watch(notificationsProvider);
    final items = state.mergedItems;
    final notifier = ref.read(notificationsProvider.notifier);

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(
              top: BorderSide(color: AppColors.lineStrong, width: 2),
              left: BorderSide(color: AppColors.lineStrong, width: 2),
              right: BorderSide(color: AppColors.lineStrong, width: 2),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                decoration: const BoxDecoration(
                  color: AppColors.blue100,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                  border: Border(
                    bottom: BorderSide(color: AppColors.line, width: 2),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      t.notifHeading,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                    ),
                    const Spacer(),
                    if (state.totalUnreadCount > 0)
                      TextButton(
                        onPressed:
                            state.markingAll ? null : notifier.markAllRead,
                        child: Text(
                          state.markingAll ? t.notifMarkingAll : t.notifMarkAll,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.blue600,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    IconButton(
                      icon: const Icon(
                        RemixIcons.closeLine,
                        color: AppColors.navy900,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.loading && items.isEmpty
                    ? Center(
                        child: Text(
                          t.notifLoading,
                          style: AppTextStyles.bodyMuted,
                        ),
                      )
                    : state.error.isNotEmpty && items.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    state.error,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodyMuted,
                                  ),
                                  const SizedBox(height: 12),
                                  AppButton(
                                    size: AppButtonSize.sm,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () => notifier.fetch(page: 1),
                                    child: Text(t.retry),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : items.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const NotiMascot(
                                        expression: NotiExpression.tidur,
                                        size: 72,
                                        decorative: true,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        t.notifEmptyTitle,
                                        style: AppTextStyles.cardTitle,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        t.notifEmptyDesc,
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.small,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                padding: const EdgeInsets.all(12),
                                itemCount:
                                    items.length + (state.hasMore ? 1 : 0),
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (_, index) {
                                  if (index == items.length) {
                                    return AppButton(
                                      variant: AppButtonVariant.secondary,
                                      size: AppButtonSize.sm,
                                      fullWidth: true,
                                      loading: state.loadingMore,
                                      onPressed: notifier.loadMore,
                                      child: Text(t.notifLoadMore),
                                    );
                                  }
                                  return _NotificationCard(
                                    item: items[index],
                                    onTap: () =>
                                        notifier.markRead(items[index]),
                                  );
                                },
                              ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  const _NotificationCard({required this.item, required this.onTap});

  final AppNotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.watch(languageProvider));

    final (IconData icon, Color accent, Color soft, Color ink) =
        item.isImportant
            ? (
                RemixIcons.megaphoneLine,
                AppColors.coral500,
                AppColors.coralNotifSoft,
                AppColors.coralNotifInk,
              )
            : switch (item.kind) {
                'pemberitahuan' => (
                    RemixIcons.notification3Line,
                    AppColors.sun400,
                    AppColors.amberNotifSoft,
                    AppColors.amberNotifInk,
                  ),
                'saran' => (
                    RemixIcons.lightbulbLine,
                    AppColors.mint500,
                    AppColors.mintNotifSoft,
                    AppColors.mintNotifInk,
                  ),
                'system' => (
                    RemixIcons.informationLine,
                    AppColors.lineStrong,
                    AppColors.systemSoft,
                    AppColors.systemInk,
                  ),
                _ => (
                    RemixIcons.megaphoneLine,
                    AppColors.blue600,
                    AppColors.blue100,
                    AppColors.blue600,
                  ),
              };

    final timeLabel = item.isSystem
        ? item.legacyTime
        : _formatRelativeTime(item.createdAt, t.isEn);

    return Opacity(
      opacity: item.isUnread ? 1.0 : 0.88,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: item.isUnread ? AppColors.surface : AppColors.surfaceRead,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: item.isUnread ? accent : AppColors.line,
              width: 2,
            ),
            boxShadow: AppShadows.hardOffset(
              item.isUnread ? AppColors.lineStrong : AppColors.line,
              item.isUnread ? 3 : 2,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: accent, width: 2),
                ),
                child: Icon(icon, size: 18, color: ink),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppBadge(
                          label: t.notifTypeLabel(item.kind),
                          backgroundColor: soft,
                          textColor: ink,
                          fontSize: 11,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                        ),
                        if (item.isImportant) ...[
                          const SizedBox(width: 6),
                          AppBadge(
                            label: t.notifImportant,
                            backgroundColor: AppColors.coralNotifSoft,
                            textColor: AppColors.coralNotifInk,
                            fontSize: 11,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (item.isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.coral500,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.title,
                      style: AppTextStyles.label.copyWith(fontSize: 13.5),
                    ),
                    if (item.body.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        item.body,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (timeLabel.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(timeLabel, style: AppTextStyles.caption),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatRelativeTime(String? iso, bool isEn) {
  if (iso == null || iso.isEmpty) return '';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return '';
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 1) return isEn ? 'Just now' : 'Baru saja';
  if (diff.inMinutes < 60) {
    return isEn ? '${diff.inMinutes}m ago' : '${diff.inMinutes} mnt lalu';
  }
  if (diff.inHours < 24) {
    return isEn ? '${diff.inHours}h ago' : '${diff.inHours} jam lalu';
  }
  if (diff.inDays == 1) return isEn ? 'Yesterday' : 'Kemarin';
  if (diff.inDays < 30) {
    return isEn ? '${diff.inDays}d ago' : '${diff.inDays} hari lalu';
  }
  return '${dt.day}/${dt.month}/${dt.year}';
}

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
        boxShadow: [
          BoxShadow(
            color: Color(0x140F1E5C), // rgba(15, 30, 92, 0.08)
            offset: Offset(0, -4),
            blurRadius: 16,
          ),
        ],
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
