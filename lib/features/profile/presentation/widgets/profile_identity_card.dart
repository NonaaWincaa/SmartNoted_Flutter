import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';

class ProfileIdentityCard extends StatelessWidget {
  const ProfileIdentityCard({
    super.key,
    required this.t,
    required this.isWide,
    required this.isDesktop,
    required this.displayName,
    required this.email,
    required this.initials,
    required this.roleLabel,
    required this.isAdmin,
    required this.isEmailVerified,
  });

  final AppStrings t;
  final bool isWide;
  final bool isDesktop;
  final String displayName;
  final String email;
  final String initials;
  final String roleLabel;
  final bool isAdmin;
  final bool isEmailVerified;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppCardPadding.none,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md - 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 92,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 92,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.blueIce, AppColors.blue100],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border(
                        bottom: BorderSide(color: AppColors.line, width: 2),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    left: isWide ? 260 : 140,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.mintBlob.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 38,
                    right: isWide ? 220 : 60,
                    child: Transform.rotate(
                      angle: -0.2,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: AppColors.sunBlob.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -20,
                    right: -10,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.dashboardBlob.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _ProfileAvatar(initials: initials),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: AppTextStyles.displaySm.copyWith(
                                  fontSize: 22,
                                ),
                              ),
                              if (email.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(email, style: AppTextStyles.small),
                              ],
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  AppBadge(
                                    label: roleLabel,
                                    backgroundColor: isAdmin
                                        ? AppColors.adminSoft
                                        : AppColors.blue100,
                                    textColor: isAdmin
                                        ? AppColors.navy800
                                        : AppColors.blue600,
                                  ),
                                  if (isEmailVerified)
                                    AppBadge(
                                      label: t.profileVerified,
                                      icon: RemixIcons.verifiedBadgeLine,
                                      backgroundColor: AppColors.mintNotifSoft,
                                      textColor: AppColors.mintNotifInk,
                                      borderColor: AppColors.mint500,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Wrap(
                          alignment: WrapAlignment.end,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            AppButton(
                              size: AppButtonSize.sm,
                              variant: AppButtonVariant.secondary,
                              onPressed: null,
                              child: Text(t.profileEditName),
                            ),
                            AppBadge(
                              label: t.profileComingSoon,
                              backgroundColor: AppColors.systemSoft,
                              textColor: AppColors.muted,
                              fontSize: 11,
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ProfileAvatar(initials: initials),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    AppButton(
                                      size: AppButtonSize.sm,
                                      variant: AppButtonVariant.secondary,
                                      onPressed: null,
                                      child: Text(t.profileEditName),
                                    ),
                                    AppBadge(
                                      label: t.profileComingSoon,
                                      backgroundColor: AppColors.systemSoft,
                                      textColor: AppColors.muted,
                                      fontSize: 11,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ProfileAvatar(initials: initials),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  AppButton(
                                    size: AppButtonSize.sm,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: null,
                                    child: Text(t.profileEditName),
                                  ),
                                  AppBadge(
                                    label: t.profileComingSoon,
                                    backgroundColor: AppColors.systemSoft,
                                    textColor: AppColors.muted,
                                    fontSize: 11,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        const SizedBox(height: 12),
                        Text(
                          displayName,
                          style: AppTextStyles.displaySm.copyWith(fontSize: 22),
                        ),
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(email, style: AppTextStyles.small),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            AppBadge(
                              label: roleLabel,
                              backgroundColor: isAdmin
                                  ? AppColors.adminSoft
                                  : AppColors.blue100,
                              textColor: isAdmin
                                  ? AppColors.navy800
                                  : AppColors.blue600,
                            ),
                            if (isEmailVerified)
                              AppBadge(
                                label: t.profileVerified,
                                icon: RemixIcons.verifiedBadgeLine,
                                backgroundColor: AppColors.mintNotifSoft,
                                textColor: AppColors.mintNotifInk,
                                borderColor: AppColors.mint500,
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        color: AppColors.violet500,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 4),
        boxShadow: const [
          BoxShadow(color: AppColors.navy900, spreadRadius: 2, blurRadius: 0),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: AppTextStyles.displayMd.copyWith(
          color: AppColors.surface,
          fontSize: 30,
        ),
      ),
    );
  }
}
