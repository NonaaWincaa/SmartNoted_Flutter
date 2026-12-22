import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/loading_spinner.dart';
import '../admin_shared.dart';
import 'admin_message_widgets.dart';

class AdminMessageForm extends StatelessWidget {
  const AdminMessageForm({
    super.key,
    required this.s,
    required this.isEn,
    required this.formError,
    required this.fieldErrors,
    required this.type,
    required this.onTypeChange,
    required this.titleCtrl,
    required this.bodyCtrl,
    required this.level,
    required this.onLevelChange,
    required this.expiresAt,
    required this.onPickExpiry,
    required this.onClearExpiry,
    required this.audience,
    required this.onAudienceChange,
    required this.selectedRoles,
    required this.onRolesChange,
    required this.userSearchCtrl,
    required this.selectedUsers,
    required this.onRemoveUser,
    required this.searchingUsers,
    required this.userResults,
    required this.onSelectUser,
    required this.estimatedRecipients,
    required this.sending,
    required this.onSend,
    required this.userCount,
    required this.adminCount,
    required this.typeMeta,
  });

  final AppStrings s;
  final bool isEn;
  final String formError;
  final Map<String, String> fieldErrors;
  final String type;
  final ValueChanged<String> onTypeChange;
  final TextEditingController titleCtrl;
  final TextEditingController bodyCtrl;
  final String level;
  final ValueChanged<String> onLevelChange;
  final DateTime? expiresAt;
  final VoidCallback onPickExpiry;
  final VoidCallback onClearExpiry;
  final String audience;
  final ValueChanged<String> onAudienceChange;
  final List<String> selectedRoles;
  final ValueChanged<List<String>> onRolesChange;
  final TextEditingController userSearchCtrl;
  final List<Map<String, dynamic>> selectedUsers;
  final ValueChanged<int> onRemoveUser;
  final bool searchingUsers;
  final List<Map<String, dynamic>> userResults;
  final ValueChanged<Map<String, dynamic>> onSelectUser;
  final int estimatedRecipients;
  final bool sending;
  final VoidCallback onSend;

  final int userCount;
  final int adminCount;
  final (IconData, Color, Color, Color) Function(String, bool) typeMeta;

  @override
  Widget build(BuildContext context) {
    final types = <(String key, String label, String desc, IconData icon)>[
      (
        'pengumuman',
        s.adminAnnouncementLabel,
        s.adminAnnouncementDesc,
        RemixIcons.megaphoneLine,
      ),
      (
        'pemberitahuan',
        s.adminNoticeLabel,
        s.adminNoticeDesc,
        RemixIcons.notification3Line,
      ),
      ('saran', s.adminTipsLabel, s.adminTipsDesc, RemixIcons.lightbulbLine),
    ];

    final canSend =
        titleCtrl.text.trim().isNotEmpty &&
        bodyCtrl.text.trim().isNotEmpty &&
        estimatedRecipients > 0 &&
        !sending;

    final levelField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.adminPriorityLevelLabel,
          style: AppTextStyles.label.copyWith(fontSize: 13.5),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SizedBox(
              height: 42,
              child: AdminFilterChip(
                label: 'Info',
                active: level == 'info',
                onTap: () => onLevelChange('info'),
              ),
            ),
            SizedBox(
              height: 42,
              child: AdminFilterChip(
                label: s.adminImportantLabel,
                active: level == 'penting',
                activeBg: AppColors.dangerButton,
                onTap: () => onLevelChange('penting'),
              ),
            ),
          ],
        ),
      ],
    );
    final expiryField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.adminExpiresLabel,
          style: AppTextStyles.label.copyWith(fontSize: 13.5),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppButton(
              size: AppButtonSize.sm,
              variant: AppButtonVariant.secondary,
              icon: RemixIcons.calendarEventLine,
              onPressed: onPickExpiry,
              child: Text(
                expiresAt != null
                    ? adminFormatDateTime(
                        expiresAt!.toIso8601String(),
                        isEn: isEn,
                      )
                    : s.adminSetDate,
              ),
            ),
            if (expiresAt != null)
              IconButton(
                icon: const Icon(RemixIcons.closeLine, size: 18),
                onPressed: onClearExpiry,
              ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.adminSendNewMessage,
          style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 2),
        Text(s.adminSendNewMessageDesc, style: AppTextStyles.caption),
        const SizedBox(height: 16),
        if (formError.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.coralNotifSoft,
              borderRadius: AppRadius.smAll,
              border: Border.all(color: AppColors.coral500, width: 1.5),
            ),
            child: Text(
              formError,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.coralNotifInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          s.adminMessageTypeLabel,
          style: AppTextStyles.label.copyWith(fontSize: 13.5),
        ),
        const SizedBox(height: 8),
        Column(
          children: [
            for (final t in types) ...[
              AdminMessageTypeOption(
                label: t.$2,
                desc: t.$3,
                icon: t.$4,
                active: type == t.$1,
                accent: typeMeta(t.$1, isEn).$2,
                soft: typeMeta(t.$1, isEn).$3,
                ink: typeMeta(t.$1, isEn).$4,
                onTap: () => onTypeChange(t.$1),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: titleCtrl,
          label: s.adminTitleWithLength(titleCtrl.text.length),
          hintText: s.adminTitleHint,
          maxLength: 120,
          errorText: fieldErrors['title'],
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: bodyCtrl,
          label: s.adminBodyWithLength(bodyCtrl.text.length),
          hintText: s.adminBodyHint,
          maxLines: 4,
          maxLength: 1000,
          errorText: fieldErrors['body'],
          helperText: s.adminBodyHelper,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 480) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [levelField, const SizedBox(height: 20), expiryField],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: levelField),
                const SizedBox(width: 24),
                Expanded(child: expiryField),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          s.adminTargetRecipientsLabel,
          style: AppTextStyles.label.copyWith(fontSize: 13.5),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AdminFilterChip(
              label: s.adminAllUsersLabel,
              active: audience == 'all',
              onTap: () => onAudienceChange('all'),
            ),
            AdminFilterChip(
              label: s.adminByRoleLabel,
              active: audience == 'role',
              onTap: () => onAudienceChange('role'),
            ),
            AdminFilterChip(
              label: s.adminSpecificUsersLabel,
              active: audience == 'users',
              onTap: () => onAudienceChange('users'),
            ),
          ],
        ),
        if (audience == 'role') ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            children: [
              FilterChip(
                label: Text('User ($userCount)'),
                selected: selectedRoles.contains('user'),
                onSelected: (v) {
                  final next = v
                      ? {...selectedRoles, 'user'}.toList()
                      : selectedRoles.where((r) => r != 'user').toList();
                  onRolesChange(next);
                },
              ),
              FilterChip(
                label: Text('Admin ($adminCount)'),
                selected: selectedRoles.contains('admin'),
                onSelected: (v) {
                  final next = v
                      ? {...selectedRoles, 'admin'}.toList()
                      : selectedRoles.where((r) => r != 'admin').toList();
                  onRolesChange(next);
                },
              ),
            ],
          ),
        ],
        if (audience == 'users') ...[
          const SizedBox(height: 10),
          AppTextField(
            controller: userSearchCtrl,
            hintText: s.adminSearchUserHint,
            prefixIcon: RemixIcons.searchLine,
          ),
          if (selectedUsers.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final u in selectedUsers)
                  Chip(
                    label: Text(
                      u['name']?.toString() ?? '',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.navy900,
                      ),
                    ),
                    onDeleted: () => onRemoveUser((u['id'] as num).toInt()),
                  ),
              ],
            ),
          ],
          if (searchingUsers)
            const Padding(
              padding: EdgeInsets.all(8),
              child: LoadingSpinner(text: ''),
            )
          else if (userResults.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.systemSoft,
                borderRadius: AppRadius.smAll,
                border: Border.all(color: AppColors.line, width: 1.5),
              ),
              child: Column(
                children: [
                  for (final u in userResults)
                    ListTile(
                      dense: true,
                      title: Text(
                        u['name']?.toString() ?? '',
                        style: AppTextStyles.label.copyWith(fontSize: 13.5),
                      ),
                      subtitle: Text(
                        u['email']?.toString() ?? '',
                        style: AppTextStyles.caption,
                      ),
                      trailing: Icon(
                        selectedUsers.any((s) => s['id'] == u['id'])
                            ? RemixIcons.checkLine
                            : RemixIcons.addLine,
                        color: AppColors.blue600,
                      ),
                      onTap: () => onSelectUser(u),
                    ),
                ],
              ),
            ),
          ],
        ],
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final estimate = AdminPill.info(
              s.adminEstimatedRecipients(estimatedRecipients),
            );
            final sendButton = AppButton(
              size: AppButtonSize.md,
              fullWidth: constraints.maxWidth < 480,
              icon: RemixIcons.sendPlane2Line,
              loading: sending,
              onPressed: canSend ? onSend : null,
              child: Text(s.adminSendMessageSubmit),
            );
            if (constraints.maxWidth < 480) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(alignment: Alignment.centerLeft, child: estimate),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: sendButton,
                  ),
                ],
              );
            }
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [estimate, sendButton],
            );
          },
        ),
      ],
    );
  }
}
