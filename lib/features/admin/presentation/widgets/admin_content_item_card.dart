import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../admin_shared.dart';

class AdminContentItemCard extends StatelessWidget {
  const AdminContentItemCard({
    super.key,
    required this.item,
    required this.subtab,
    required this.onInspect,
    required this.isEn,
    required this.formattedDate,
    required this.priorityLabel,
    required this.activeLabel,
  });

  final Map<String, dynamic> item;
  final String subtab;
  final VoidCallback onInspect;
  final bool isEn;
  final String formattedDate;
  final String priorityLabel;
  final String activeLabel;

  @override
  Widget build(BuildContext context) {
    final title = item['title']?.toString() ?? '-';
    final owner = item['owner'] as Map<String, dynamic>?;
    final ownerName = owner?['name']?.toString() ?? '-';

    final icon = subtab == 'cloud'
        ? RemixIcons.fileTextLine
        : subtab == 'kolaborasi'
        ? RemixIcons.chatSmile2Line
        : RemixIcons.calendarEventLine;

    Widget badge;
    if (subtab == 'kalender') {
      final p = item['priority']?.toString() ?? 'medium';
      badge = p == 'high'
          ? AdminPill.danger(priorityLabel)
          : p == 'low'
          ? AdminPill.muted(priorityLabel)
          : AdminPill.warning(priorityLabel);
    } else if (subtab == 'cloud') {
      badge = AdminPill.muted(item['type']?.toString() ?? 'FILE');
    } else {
      badge = item['is_active'] == true
          ? AdminPill.success(activeLabel, dotColor: AppColors.mint500)
          : AdminPill.muted(activeLabel, dotColor: AppColors.muted);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.blueIce,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.line, width: 1),
            ),
            child: Icon(icon, size: 18, color: AppColors.blue600),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AdminAvatar(name: ownerName, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          ownerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    badge,
                    Text(formattedDate, style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onInspect,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.lineStrong, width: 1.5),
              ),
              child: const Icon(
                RemixIcons.eyeLine,
                size: 18,
                color: AppColors.navy900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
