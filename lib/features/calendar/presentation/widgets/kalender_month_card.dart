import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/kalender_task_model.dart';

class KalenderMonthCard extends StatelessWidget {
  const KalenderMonthCard({
    super.key,
    required this.t,
    required this.focusedMonth,
    required this.selectedDateIso,
    required this.tasks,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onToday,
    required this.onSelectDate,
  });

  final AppStrings t;
  final DateTime focusedMonth;
  final String? selectedDateIso;
  final List<KalenderTaskModel> tasks;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onToday;
  final ValueChanged<String?> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final isEn = t.isEn;
    final months = isEn
        ? const [
            'January',
            'February',
            'March',
            'April',
            'May',
            'June',
            'July',
            'August',
            'September',
            'October',
            'November',
            'December',
          ]
        : const [
            'Januari',
            'Februari',
            'Maret',
            'April',
            'Mei',
            'Juni',
            'Juli',
            'Agustus',
            'September',
            'Oktober',
            'November',
            'Desember',
          ];

    final weekdays = isEn
        ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        : const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1; // Monday = 1 -> 0 blanks
    final totalCells = leadingBlanks + daysInMonth;
    final rows = (totalCells / 7).ceil();

    final tasksByDate = <String, List<KalenderTaskModel>>{};
    for (final task in tasks) {
      final d = task.parsedDate;
      if (d == null) continue;
      final key = KalenderTaskModel.formatIsoDate(d);
      tasksByDate.putIfAbsent(key, () => []).add(task);
    }

    final now = DateTime.now();
    final todayIso = KalenderTaskModel.formatIsoDate(now);

    return AppCard(
      padding: AppCardPadding.md,
      borderColor: AppColors.lineStrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                RemixIcons.calendarLine,
                color: AppColors.coral500,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${months[focusedMonth.month - 1]} ${focusedMonth.year}',
                  style: AppTextStyles.cardTitle,
                ),
              ),
              AppButton(
                size: AppButtonSize.sm,
                variant: AppButtonVariant.secondary,
                onPressed: onToday,
                child: Text(isEn ? 'Today' : 'Hari Ini'),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onPrevMonth,
                icon: const Icon(RemixIcons.arrowLeftSLine),
                tooltip: isEn ? 'Previous month' : 'Bulan sebelumnya',
              ),
              IconButton(
                onPressed: onNextMonth,
                icon: const Icon(RemixIcons.arrowRightSLine),
                tooltip: isEn ? 'Next month' : 'Bulan berikutnya',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (int row = 0; row < rows; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  for (int col = 0; col < 7; col++)
                    Expanded(
                      child: _buildDayCell(
                        index: row * 7 + col,
                        leadingBlanks: leadingBlanks,
                        daysInMonth: daysInMonth,
                        focusedMonth: focusedMonth,
                        todayIso: todayIso,
                        selectedDateIso: selectedDateIso,
                        tasksByDate: tasksByDate,
                        onSelectDate: onSelectDate,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required int index,
    required int leadingBlanks,
    required int daysInMonth,
    required DateTime focusedMonth,
    required String todayIso,
    required String? selectedDateIso,
    required Map<String, List<KalenderTaskModel>> tasksByDate,
    required ValueChanged<String?> onSelectDate,
  }) {
    final dayNumber = index - leadingBlanks + 1;
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 44);
    }

    final date = DateTime(focusedMonth.year, focusedMonth.month, dayNumber);
    final iso = KalenderTaskModel.formatIsoDate(date);
    final dayTasks = tasksByDate[iso] ?? const [];
    final isToday = iso == todayIso;
    final isSelected = iso == selectedDateIso;

    Color bg = Colors.transparent;
    Color border = Colors.transparent;
    Color textColor = AppColors.navy900;

    if (isSelected) {
      bg = AppColors.coral500;
      border = AppColors.coral500;
      textColor = AppColors.surface;
    } else if (isToday) {
      bg = AppColors.coralSoft;
      border = AppColors.coral500;
      textColor = AppColors.coral500;
    } else if (dayTasks.isNotEmpty) {
      bg = AppColors.blue100.withValues(alpha: 0.45);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: AppRadius.smAll,
        onTap: () => onSelectDate(isSelected ? null : iso),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.smAll,
            border: Border.all(color: border, width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$dayNumber',
                style: AppTextStyles.small.copyWith(
                  fontWeight: isToday || isSelected
                      ? FontWeight.w700
                      : FontWeight.w600,
                  color: textColor,
                ),
              ),
              if (dayTasks.isNotEmpty) ...[
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final task in dayTasks.take(3))
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? AppColors.surface
                              : _priorityColor(task.priority),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static Color _priorityColor(String priority) {
    switch (priority) {
      case 'high':
        return AppColors.coral500;
      case 'low':
        return AppColors.mint500;
      default:
        return AppColors.sun400;
    }
  }
}
