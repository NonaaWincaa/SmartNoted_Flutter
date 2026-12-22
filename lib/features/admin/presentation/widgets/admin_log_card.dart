import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../admin_shared.dart';

class AdminLogCard extends StatelessWidget {
  const AdminLogCard({
    super.key,
    required this.log,
    required this.isEn,
    required this.actionLabel,
    required this.formattedDate,
    required this.byLabel,
    required this.recipientsLabel,
  });

  final Map<String, dynamic> log;
  final bool isEn;
  final String actionLabel;
  final String formattedDate;
  final String byLabel;
  final String recipientsLabel;

  @override
  Widget build(BuildContext context) {
    final action = log['action']?.toString() ?? '';
    final targetName = log['target_name']?.toString() ?? '';
    final targetEmail = log['target_email']?.toString() ?? '';
    final metadata = log['metadata'] as Map<String, dynamic>? ?? const {};

    final (Color bg, Color fg) = switch (action) {
      'update_role' => (AppColors.blue100, AppColors.blue600),
      'delete_user' => (AppColors.coralNotifSoft, AppColors.coral500),
      'send_announcement' => (AppColors.mintNotifSoft, AppColors.mint500),
      'revoke_announcement' => (AppColors.amberNotifSoft, AppColors.sun400),
      _ => (AppColors.systemSoft, AppColors.navy900),
    };
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;
    final actionBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        actionLabel.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 180, child: actionBadge),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (targetName.isNotEmpty) ...[
                        Text(
                          targetName,
                          style: AppTextStyles.label.copyWith(fontSize: 14),
                        ),
                        if (targetEmail.isNotEmpty)
                          Text(targetEmail, style: AppTextStyles.caption),
                      ],
                      if (action == 'update_role')
                        AdminPill.info(
                          '${metadata['old_role'] ?? '?'} → ${metadata['new_role'] ?? '?'}',
                        ),
                      if (action == 'send_announcement' ||
                          action == 'revoke_announcement') ...[
                        if (metadata['title'] != null)
                          Text(
                            metadata['title'].toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label.copyWith(fontSize: 13.5),
                          ),
                        if (metadata['recipients_count'] != null)
                          Text(
                            '$recipientsLabel: ${metadata['recipients_count']}',
                            style: AppTextStyles.caption,
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 160,
                  child: Text(
                    byLabel,
                    style: AppTextStyles.caption.copyWith(
                      fontStyle: FontStyle.italic,
                      fontSize: 11.5,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 150,
                  child: Text(
                    formattedDate,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    actionBadge,
                    const Spacer(),
                    Text(
                      formattedDate,
                      style: AppTextStyles.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (targetName.isNotEmpty) ...[
                  Text(
                    targetName,
                    style: AppTextStyles.label.copyWith(fontSize: 14),
                  ),
                  if (targetEmail.isNotEmpty)
                    Text(targetEmail, style: AppTextStyles.caption),
                  const SizedBox(height: 8),
                ],
                if (action == 'update_role')
                  AdminPill.info(
                    '${metadata['old_role'] ?? '?'} → ${metadata['new_role'] ?? '?'}',
                  ),
                if (action == 'send_announcement' ||
                    action == 'revoke_announcement')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (metadata['title'] != null)
                        Text(
                          metadata['title'].toString(),
                          style: AppTextStyles.label.copyWith(fontSize: 13.5),
                        ),
                      if (metadata['recipients_count'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '$recipientsLabel: ${metadata['recipients_count']}',
                            style: AppTextStyles.caption,
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 10),
                Text(
                  byLabel,
                  style: AppTextStyles.caption.copyWith(
                    fontStyle: FontStyle.italic,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
    );
  }
}
