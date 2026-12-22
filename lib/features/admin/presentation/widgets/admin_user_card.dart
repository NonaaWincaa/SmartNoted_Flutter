import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../admin_shared.dart';

class AdminUserCard extends StatelessWidget {
  const AdminUserCard({
    super.key,
    required this.user,
    required this.isSelf,
    required this.isLastAdmin,
    required this.isUpdating,
    required this.onRoleChange,
    required this.onDelete,
    required this.isEn,
    // Using simple labels/strings to keep it decoupled from AppStrings if possible,
    // or just pass the required text.
    required this.youLabel,
    required this.lastActiveLabel,
    required this.roleLabel,
    required this.deleteLabel,
    required this.formattedLastActive,
    required this.isRecentlyActive,
    required this.formattedStorage,
  });

  final Map<String, dynamic> user;
  final bool isSelf;
  final bool isLastAdmin;
  final bool isUpdating;
  final ValueChanged<String> onRoleChange;
  final VoidCallback onDelete;
  final bool isEn;

  final String youLabel;
  final String lastActiveLabel;
  final String roleLabel;
  final String deleteLabel;
  final String formattedLastActive;
  final bool isRecentlyActive;
  final String formattedStorage;

  @override
  Widget build(BuildContext context) {
    final name = user['name']?.toString() ?? '-';
    final email = user['email']?.toString() ?? '';
    final role = user['role']?.toString() ?? 'user';
    final usedPct = ((user['cloud_used_percent'] as num?)?.toDouble() ?? 0)
        .clamp(0.0, 100.0);
    final nearFull = usedPct >= 90;
    final locked = isSelf || isLastAdmin;
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isSelf ? AppColors.blueIce : AppColors.surface,
        borderRadius: AppRadius.smAll,
        border: Border.all(
          color: isSelf ? AppColors.blue500 : AppColors.line,
          width: 1.5,
        ),
      ),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 4,
                  child: Row(
                    children: [
                      AdminAvatar(name: name, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label.copyWith(
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        lastActiveLabel,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      isRecentlyActive
                          ? AdminPill.success(
                              formattedLastActive,
                              dotColor: AppColors.mint500,
                            )
                          : Text(
                              formattedLastActive,
                              style: AppTextStyles.small.copyWith(fontSize: 13),
                            ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'CLOUD',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          Text(
                            formattedStorage,
                            style: AppTextStyles.caption.copyWith(
                              color: nearFull
                                  ? AppColors.coralNotifInk
                                  : AppColors.navy900,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: AppRadius.pillAll,
                        child: Container(
                          height: 6,
                          color: AppColors.line,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: (usedPct / 100).clamp(0.0, 1.0),
                              child: Container(
                                color: nearFull
                                    ? AppColors.coral500
                                    : AppColors.blue600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(roleLabel, style: AppTextStyles.caption),
                          const SizedBox(width: 8),
                          Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: locked
                                  ? AppColors.systemSoft
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.lineStrong,
                                width: 1.5,
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: role,
                                isDense: true,
                                style: AppTextStyles.label.copyWith(
                                  fontSize: 13,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'user',
                                    child: Text('User'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'admin',
                                    child: Text('Admin'),
                                  ),
                                ],
                                onChanged: (locked || isUpdating)
                                    ? null
                                    : (val) {
                                        if (val != null) onRoleChange(val);
                                      },
                              ),
                            ),
                          ),
                        ],
                      ),
                      AppButton(
                        size: AppButtonSize.sm,
                        variant: AppButtonVariant.danger,
                        onPressed: locked ? null : onDelete,
                        child: Text(deleteLabel),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AdminAvatar(name: name, size: 38),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                name,
                                style: AppTextStyles.label.copyWith(
                                  fontSize: 14.5,
                                ),
                              ),
                              if (isSelf) AdminPill.info(youLabel),
                            ],
                          ),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    role == 'admin'
                        ? AdminPill.info('Admin')
                        : AdminPill.muted('User'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lastActiveLabel,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 10,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          isRecentlyActive
                              ? AdminPill.success(
                                  formattedLastActive,
                                  dotColor: AppColors.mint500,
                                )
                              : Text(
                                  formattedLastActive,
                                  style: AppTextStyles.small.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text(
                                'CLOUD',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              Text(
                                formattedStorage,
                                style: AppTextStyles.caption.copyWith(
                                  color: nearFull
                                      ? AppColors.coralNotifInk
                                      : AppColors.navy900,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: AppRadius.pillAll,
                            child: Container(
                              height: 6,
                              color: AppColors.line,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: (usedPct / 100).clamp(0.0, 1.0),
                                  child: Container(
                                    color: nearFull
                                        ? AppColors.coral500
                                        : AppColors.blue600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(roleLabel, style: AppTextStyles.caption),
                        const SizedBox(width: 8),
                        Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: locked
                                ? AppColors.systemSoft
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.lineStrong,
                              width: 1.5,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: role,
                              isDense: true,
                              style: AppTextStyles.label.copyWith(fontSize: 13),
                              items: const [
                                DropdownMenuItem(
                                  value: 'user',
                                  child: Text('User'),
                                ),
                                DropdownMenuItem(
                                  value: 'admin',
                                  child: Text('Admin'),
                                ),
                              ],
                              onChanged: (locked || isUpdating)
                                  ? null
                                  : (val) {
                                      if (val != null) onRoleChange(val);
                                    },
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppButton(
                      size: AppButtonSize.sm,
                      variant: AppButtonVariant.danger,
                      onPressed: locked ? null : onDelete,
                      child: Text(deleteLabel),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
