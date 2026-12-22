import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';

class ProfileSecurityCard extends StatelessWidget {
  const ProfileSecurityCard({
    super.key,
    required this.t,
    required this.onLogoutTap,
  });

  final AppStrings t;
  final VoidCallback onLogoutTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _TopicIconBox(
                icon: RemixIcons.lock2Line,
                bg: AppColors.blue100,
                fg: AppColors.blue600,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.profileSecurityTitle,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(t.profileSecuritySubtitle, style: AppTextStyles.small),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (MediaQuery.sizeOf(context).width >= 900)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppButton(
                      size: AppButtonSize.sm,
                      variant: AppButtonVariant.secondary,
                      onPressed: null,
                      child: Text(t.profileChangePassword),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      t.profileComingSoon,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: onLogoutTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.dangerDark,
                    minimumSize: const Size(44, 44),
                  ),
                  icon: const Icon(RemixIcons.logoutBoxRLine, size: 18),
                  label: Text(
                    t.profileLogOut,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.dangerDark,
                    ),
                  ),
                ),
              ],
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppButton(
                  size: AppButtonSize.sm,
                  variant: AppButtonVariant.secondary,
                  onPressed: null,
                  child: Text(t.profileChangePassword),
                ),
                Text(
                  t.profileComingSoon,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton.icon(
                  onPressed: onLogoutTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.dangerDark,
                    minimumSize: const Size(44, 44),
                  ),
                  icon: const Icon(RemixIcons.logoutBoxRLine, size: 18),
                  label: Text(
                    t.profileLogOut,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.dangerDark,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class ProfileNotificationsCard extends StatelessWidget {
  const ProfileNotificationsCard({
    super.key,
    required this.t,
    required this.notifSaved,
    required this.calendarReminders,
    required this.collabInvites,
    required this.onToggleCalendar,
    required this.onToggleCollab,
  });

  final AppStrings t;
  final bool notifSaved;
  final bool calendarReminders;
  final bool collabInvites;
  final ValueChanged<bool> onToggleCalendar;
  final ValueChanged<bool> onToggleCollab;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const _TopicIconBox(
                icon: RemixIcons.notification3Line,
                bg: AppColors.amberNotifSoft,
                fg: AppColors.sunInk,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.profileNotifTitle,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(t.profileNotifSubtitle, style: AppTextStyles.small),
                  ],
                ),
              ),
              if (notifSaved)
                AppBadge(
                  label: t.profileNotifSaved,
                  icon: RemixIcons.checkLine,
                  backgroundColor: AppColors.mintNotifSoft,
                  textColor: AppColors.mintNotifInk,
                  borderColor: AppColors.mint500,
                  fontSize: 11,
                ),
            ],
          ),
          const SizedBox(height: 18),
          _NotifSwitchRow(
            title: t.profileNotifCalendarTitle,
            subtitle: t.profileNotifCalendarDesc,
            value: calendarReminders,
            onChanged: onToggleCalendar,
          ),
          const Divider(height: 24, color: AppColors.line),
          _NotifSwitchRow(
            title: t.profileNotifCollabTitle,
            subtitle: t.profileNotifCollabDesc,
            value: collabInvites,
            onChanged: onToggleCollab,
          ),
        ],
      ),
    );
  }
}

class ProfilePrivacyCard extends StatelessWidget {
  const ProfilePrivacyCard({
    super.key,
    required this.t,
    required this.isWide,
    required this.onOpenCloud,
  });

  final AppStrings t;
  final bool isWide;
  final VoidCallback onOpenCloud;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppCardPadding.md,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        spacing: 12,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 600 : double.infinity,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _TopicIconBox(
                  icon: RemixIcons.shieldCheckLine,
                  bg: AppColors.mintNotifSoft,
                  fg: AppColors.mintDark,
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.profilePrivacyTitle,
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(t.profilePrivacyDesc, style: AppTextStyles.small),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onOpenCloud,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t.profileViewMyFiles,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.blue600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    RemixIcons.arrowRightSLine,
                    size: 18,
                    color: AppColors.blue600,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicIconBox extends StatelessWidget {
  const _TopicIconBox({required this.icon, required this.bg, required this.fg});

  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Icon(icon, size: 22, color: fg),
    );
  }
}

class _NotifSwitchRow extends StatelessWidget {
  const _NotifSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.label.copyWith(fontSize: 14.5)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTextStyles.caption),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch(
          value: value,
          activeThumbColor: AppColors.surface,
          activeTrackColor: AppColors.blue600,
          inactiveThumbColor: AppColors.surface,
          inactiveTrackColor: AppColors.lineStrong,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
