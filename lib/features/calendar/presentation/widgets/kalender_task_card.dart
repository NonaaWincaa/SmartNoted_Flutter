import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/kalender_task_model.dart';

class KalenderTaskCard extends StatelessWidget {
  const KalenderTaskCard({
    super.key,
    required this.t,
    required this.task,
    required this.onEdit,
    required this.onDelete,
  });

  final AppStrings t;
  final KalenderTaskModel task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isEn = t.isEn;
    final style = _priorityStyle(task.priority, isEn: isEn);
    final formattedDate =
        KalenderTaskModel.formatDisplayDate(task.date, isEn: isEn);

    return AppCard(
      padding: AppCardPadding.md,
      borderColor: style.borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: style.bgColor,
                  borderRadius: AppRadius.smAll,
                  border: Border.all(color: style.borderColor, width: 1.5),
                ),
                child: Icon(
                  RemixIcons.calendarCheckLine,
                  color: style.fgColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppBadge(
                          label: style.label,
                          backgroundColor: style.bgColor,
                          textColor: style.fgColor,
                          borderColor: style.borderColor,
                        ),
                        _MetaPill(
                          icon: RemixIcons.calendarEventLine,
                          text: formattedDate,
                          highlight: task.isToday,
                        ),
                        if (task.time != null && task.time!.trim().isNotEmpty)
                          _MetaPill(
                            icon: RemixIcons.timeLine,
                            text: task.time!.trim(),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(
                  RemixIcons.pencilLine,
                  size: 19,
                  color: AppColors.navy800,
                ),
                tooltip: isEn ? 'Edit task' : 'Edit tugas',
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  RemixIcons.deleteBin6Line,
                  size: 19,
                  color: AppColors.dangerDark,
                ),
                tooltip: isEn ? 'Delete task' : 'Hapus tugas',
              ),
            ],
          ),
          if (task.note != null && task.note!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bgDashboard,
                borderRadius: AppRadius.smAll,
                border: Border.all(color: AppColors.line),
              ),
              child: Text(
                task.note!.trim(),
                style: AppTextStyles.bodyMuted.copyWith(fontSize: 13.5),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static ({
    String label,
    Color bgColor,
    Color fgColor,
    Color borderColor,
  }) _priorityStyle(String priority, {required bool isEn}) {
    switch (priority) {
      case 'high':
        return (
          label: isEn ? 'High Priority' : 'Prioritas Tinggi',
          bgColor: AppColors.coralSoft,
          fgColor: AppColors.coral500,
          borderColor: AppColors.coral500.withValues(alpha: 0.6),
        );
      case 'low':
        return (
          label: isEn ? 'Low Priority' : 'Prioritas Rendah',
          bgColor: AppColors.featureMintIconBg,
          fgColor: AppColors.featureMintTagFg,
          borderColor: AppColors.mint500.withValues(alpha: 0.6),
        );
      default:
        return (
          label: isEn ? 'Medium Priority' : 'Prioritas Sedang',
          bgColor: AppColors.sunSoft,
          fgColor: AppColors.kpiSunEnd,
          borderColor: AppColors.sun400.withValues(alpha: 0.7),
        );
    }
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.text,
    this.highlight = false,
  });

  final IconData icon;
  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlight ? AppColors.blue100 : AppColors.bgDashboard,
        borderRadius: AppRadius.pillAll,
        border: Border.all(
          color: highlight ? AppColors.blue600 : AppColors.line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: highlight ? AppColors.blue600 : AppColors.muted,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: highlight ? AppColors.blue600 : AppColors.navy800,
            ),
          ),
        ],
      ),
    );
  }
}
