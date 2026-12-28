import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';

class KalenderHeaderBanner extends StatelessWidget {
  const KalenderHeaderBanner({
    super.key,
    required this.t,
    required this.isWide,
    required this.totalTasks,
    required this.todayTasks,
    required this.highPriorityTasks,
  });

  final AppStrings t;
  final bool isWide;
  final int totalTasks;
  final int todayTasks;
  final int highPriorityTasks;

  @override
  Widget build(BuildContext context) {
    final isEn = t.isEn;
    final highPct = totalTasks > 0
        ? (highPriorityTasks / totalTasks).clamp(0.0, 1.0)
        : 0.0;

    final headerText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBadge(
          label: isEn ? 'Smart Calendar' : 'Kalender Tugas',
          icon: RemixIcons.calendarEventLine,
          backgroundColor: AppColors.surface,
          textColor: AppColors.navy900,
          borderColor: AppColors.coral500,
        ),
        const SizedBox(height: 10),
        Text(
          isEn ? 'Task & Deadline Planner' : 'Jadwal & Deadline Kuliah',
          style: AppTextStyles.displayMd.copyWith(fontSize: isWide ? 32 : 26),
        ),
        const SizedBox(height: 4),
        Text(
          isEn
              ? 'Keep track of every assignment, exam, and deadline in one clean view.'
              : 'Catat deadline kuliahmu dan pantau semua tugas dalam satu pandangan rapi.',
          style: AppTextStyles.bodyMuted,
        ),
      ],
    );

    final summaryCard = AppCard(
      padding: AppCardPadding.md,
      borderColor: AppColors.lineStrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  isEn ? 'Task Summary' : 'Ringkasan Tugas',
                  style: AppTextStyles.small.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  isEn
                      ? '$totalTasks total · $todayTasks today'
                      : '$totalTasks tugas · $todayTasks hari ini',
                  textAlign: TextAlign.end,
                  style: AppTextStyles.label.copyWith(fontSize: 13.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: AppRadius.pillAll,
            child: Container(
              height: 10,
              color: AppColors.coralSoft,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: highPct < 0.02 && highPriorityTasks > 0
                      ? 0.04
                      : highPct,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.coral500,
                      borderRadius: AppRadius.pillAll,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            highPriorityTasks > 0
                ? (isEn
                    ? '$highPriorityTasks high-priority task(s) need attention.'
                    : '$highPriorityTasks tugas prioritas tinggi perlu segera diselesaikan.')
                : (isEn
                    ? 'All deadlines are under control!'
                    : 'Semua deadline masih terkendali!'),
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );

    return Container(
      padding: EdgeInsets.all(isWide ? 26 : 18),
      decoration: BoxDecoration(
        color: AppColors.coralSoft,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.coral500, width: 2),
        boxShadow: AppShadows.card3d,
      ),
      child: isWide
          ? Row(
              children: [
                Expanded(flex: 6, child: headerText),
                const SizedBox(width: 24),
                Expanded(flex: 4, child: summaryCard),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [headerText, const SizedBox(height: 16), summaryCard],
            ),
    );
  }
}

class KalenderAddCard extends StatelessWidget {
  const KalenderAddCard({
    super.key,
    required this.t,
    required this.isWide,
    required this.onAdd,
  });

  final AppStrings t;
  final bool isWide;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isEn = t.isEn;
    final icon = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.coralSoft,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.coral500, width: 1.5),
      ),
      child: const Icon(
        RemixIcons.calendarTodoLine,
        color: AppColors.coral500,
        size: 24,
      ),
    );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEn ? 'Add a new task or deadline' : 'Tambah tugas atau deadline baru',
          style: AppTextStyles.cardTitle,
        ),
        const SizedBox(height: 2),
        Text(
          isEn
              ? 'Set date, optional time, priority level, and notes.'
              : 'Atur tanggal, jam opsional, tingkat prioritas, dan catatan tugas.',
          style: AppTextStyles.bodyMuted.copyWith(fontSize: 13),
        ),
      ],
    );

    final btn = AppButton(
      icon: RemixIcons.addLine,
      onPressed: onAdd,
      child: Text(isEn ? 'Add Task' : 'Tambah Tugas'),
    );

    return AppCard(
      padding: AppCardPadding.md,
      borderColor: AppColors.coral500.withValues(alpha: 0.45),
      child: isWide
          ? Row(
              children: [
                icon,
                const SizedBox(width: 16),
                Expanded(child: copy),
                const SizedBox(width: 16),
                btn,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    icon,
                    const SizedBox(width: 12),
                    Expanded(child: copy),
                  ],
                ),
                const SizedBox(height: 14),
                btn,
              ],
            ),
    );
  }
}

class KalenderToolbar extends StatelessWidget {
  const KalenderToolbar({
    super.key,
    required this.t,
    required this.isWide,
    required this.searchController,
    required this.filteredCount,
    required this.activePriority,
    required this.selectedDateIso,
    required this.onClearDateFilter,
    required this.onPriorityChanged,
  });

  final AppStrings t;
  final bool isWide;
  final TextEditingController searchController;
  final int filteredCount;
  final String activePriority;
  final String? selectedDateIso;
  final VoidCallback onClearDateFilter;
  final ValueChanged<String> onPriorityChanged;

  @override
  Widget build(BuildContext context) {
    final isEn = t.isEn;
    final priorities = <({String key, String label})>[
      (key: 'ALL', label: isEn ? 'All' : 'Semua'),
      (key: 'high', label: isEn ? 'High' : 'Tinggi'),
      (key: 'medium', label: isEn ? 'Medium' : 'Sedang'),
      (key: 'low', label: isEn ? 'Low' : 'Rendah'),
    ];

    final searchField = AppTextField(
      controller: searchController,
      compact: true,
      prefixIcon: RemixIcons.searchLine,
      hintText: isEn ? 'Search tasks or notes...' : 'Cari judul atau catatan tugas...',
    );

    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final item in priorities)
          ChoiceChip(
            label: Text(item.label),
            selected: activePriority == item.key,
            onSelected: (_) => onPriorityChanged(item.key),
            selectedColor: AppColors.coralSoft,
            backgroundColor: AppColors.surface,
            labelStyle: AppTextStyles.small.copyWith(
              fontWeight: FontWeight.w600,
              color: activePriority == item.key
                  ? AppColors.coral500
                  : AppColors.navy800,
            ),
            side: BorderSide(
              color: activePriority == item.key
                  ? AppColors.coral500
                  : AppColors.lineStrong,
              width: 1.5,
            ),
          ),
        if (selectedDateIso != null)
          InputChip(
            label: Text(selectedDateIso!),
            onDeleted: onClearDateFilter,
            deleteIcon: const Icon(RemixIcons.closeLine, size: 16),
            backgroundColor: AppColors.blue100,
            labelStyle: AppTextStyles.small.copyWith(
              color: AppColors.blue600,
              fontWeight: FontWeight.w600,
            ),
            side: const BorderSide(color: AppColors.blue600, width: 1.2),
          ),
      ],
    );

    return AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isWide)
            Row(
              children: [
                Expanded(flex: 5, child: searchField),
                const SizedBox(width: 16),
                Expanded(flex: 7, child: chips),
              ],
            )
          else ...[
            searchField,
            const SizedBox(height: 12),
            chips,
          ],
          const SizedBox(height: 10),
          Text(
            isEn
                ? 'Showing $filteredCount task(s)'
                : 'Menampilkan $filteredCount tugas',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
