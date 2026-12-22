import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../admin_shared.dart';

(IconData, Color, Color, Color) adminMessageTypeMeta(String key, bool isEn) => switch (key) {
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
      _ => (
          RemixIcons.megaphoneLine,
          AppColors.blue600,
          AppColors.blue100,
          AppColors.blue600,
        ),
    };

String adminMessageTypeLabel(String key, bool isEn) => switch (key) {
      'pemberitahuan' => isEn ? 'Notice' : 'Pemberitahuan',
      'saran' => isEn ? 'Tips' : 'Saran / Tips',
      _ => isEn ? 'Announcement' : 'Pengumuman',
    };

class AdminMessageTypeOption extends StatelessWidget {
  const AdminMessageTypeOption({
    super.key,
    required this.label,
    required this.desc,
    required this.icon,
    required this.active,
    required this.accent,
    required this.soft,
    required this.ink,
    required this.onTap,
  });

  final String label;
  final String desc;
  final IconData icon;
  final bool active;
  final Color accent;
  final Color soft;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.smAll,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: active ? soft : AppColors.surface,
          borderRadius: AppRadius.smAll,
          border: Border.all(
            color: active ? accent : AppColors.line,
            width: active ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: active ? AppColors.surface : soft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accent, width: 1.2),
              ),
              child: Icon(icon, size: 17, color: ink),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.label.copyWith(fontSize: 13.5)),
                  Text(desc, style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminMessageHistoryCard extends StatelessWidget {
  const AdminMessageHistoryCard({
    super.key,
    required this.row,
    required this.onRevoke,
    required this.isEn,
    required this.typeLabel,
    required this.statusPill,
    required this.readStats,
    required this.formattedDate,
    required this.isImportant,
    required this.typeIcon,
    required this.typeAccent,
    required this.typeSoft,
    required this.typeInk,
    required this.revokeLabel,
  });

  final Map<String, dynamic> row;
  final VoidCallback onRevoke;
  final bool isEn;
  final String typeLabel;
  final Widget statusPill;
  final String readStats;
  final String formattedDate;
  final bool isImportant;
  final IconData typeIcon;
  final Color typeAccent;
  final Color typeSoft;
  final Color typeInk;
  final String revokeLabel;

  @override
  Widget build(BuildContext context) {
    final status = row['status']?.toString() ?? 'active';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              AdminPill(
                label: typeLabel,
                bg: typeSoft,
                fg: typeInk,
              ),
              if (isImportant)
                AdminPill.danger(isEn ? 'Important' : 'Penting'),
              statusPill,
            ],
          ),
          const SizedBox(height: 8),
          Text(
            row['title']?.toString() ?? '',
            style: AppTextStyles.label.copyWith(fontSize: 14.5),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                readStats,
                style: AppTextStyles.caption,
              ),
              Text(
                formattedDate,
                style: AppTextStyles.caption,
              ),
            ],
          ),
          if (status == 'active') ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                size: AppButtonSize.sm,
                variant: AppButtonVariant.danger,
                onPressed: onRevoke,
                child: Text(revokeLabel),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
