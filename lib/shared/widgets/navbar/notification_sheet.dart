import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../features/notifications/domain/notification_model.dart';
import '../../../features/notifications/presentation/notifications_controller.dart';
import '../app_badge.dart';
import '../app_button.dart';
import '../noti_mascot.dart';

void showNotificationSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _NotificationSheet(),
  );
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
