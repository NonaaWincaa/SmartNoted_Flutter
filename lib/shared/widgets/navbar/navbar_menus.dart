import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../features/auth/presentation/auth_controller.dart';
import '../app_badge.dart';
import '../confirm_dialog.dart';

void showNavbarLanguageMenu(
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

void showNavbarProfileMenu(
  BuildContext context,
  WidgetRef ref, {
  required String currentPath,
}) {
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
