import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import 'admin_shared.dart';

/// Port of `OverviewTab.jsx` matching `admin-ringkasan.png`.
class AdminOverviewTab extends StatelessWidget {
  const AdminOverviewTab({
    super.key,
    required this.data,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.onNavigateUsers,
    required this.onNavigateContent,
    this.isEn = false,
  });

  final Map<String, dynamic>? data;
  final bool loading;
  final String error;
  final VoidCallback onRetry;
  final void Function({String filter}) onNavigateUsers;
  final void Function(String subtab) onNavigateContent;
  final bool isEn;

  @override
  Widget build(BuildContext context) {
    if (loading && data == null) {
      return AppCard(
        padding: AppCardPadding.lg,
        child: Center(
          child: LoadingSpinner(
            text: isEn ? 'Loading overview...' : 'Memuat ringkasan...',
          ),
        ),
      );
    }

    if (error.isNotEmpty && data == null) {
      return AppCard(
        padding: AppCardPadding.md,
        child: AdminErrorBox(message: error, onRetry: onRetry, isEn: isEn),
      );
    }

    if (data == null) {
      return EmptyState(
        title: isEn ? 'No overview data' : 'Belum ada data ringkasan',
        description: isEn
            ? 'Statistics will appear once activity is recorded.'
            : 'Statistik akan tampil begitu ada aktivitas pengguna.',
        visual: const NotiMascot(
          expression: NotiExpression.tidur,
          size: 64,
          decorative: true,
        ),
      );
    }

    final kpi = data!['kpi'] as Map<String, dynamic>? ?? const {};
    final activeUsers =
        kpi['active_users'] as Map<String, dynamic>? ?? const {};
    final newUsers = kpi['new_users'] as Map<String, dynamic>? ?? const {};
    final cloudStorage =
        kpi['cloud_storage'] as Map<String, dynamic>? ?? const {};
    final activeRooms =
        kpi['active_rooms'] as Map<String, dynamic>? ?? const {};

    final attention = (data!['attention'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final features = (data!['features'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();

    final newDelta = (newUsers['delta'] as num?)?.toInt() ?? 0;
    final deltaStr = newDelta > 0 ? '+$newDelta' : '$newDelta';
    final addedGb = (cloudStorage['added_gb_7d'] as num?) ?? 0;
    final nearFull = (cloudStorage['near_full_count'] as num?)?.toInt() ?? 0;
    final roomsCreated = (activeRooms['created_7d'] as num?)?.toInt() ?? 0;

    final kpiCards = [
      _KpiCard(
        label: isEn ? 'Active users' : 'Pengguna aktif',
        value: adminFormatNumber(
          (activeUsers['count'] as num?) ?? 0,
          isEn: isEn,
        ),
        icon: RemixIcons.userSmileLine,
        gradient: const [AppColors.blue600, AppColors.blue500],
        metaText: isEn
            ? 'of ${adminFormatNumber((activeUsers['total_users'] as num?) ?? 0, isEn: true)} registered'
            : 'dari ${adminFormatNumber((activeUsers['total_users'] as num?) ?? 0)} pengguna terdaftar',
      ),
      _KpiCard(
        label: isEn ? 'New users' : 'Pengguna baru',
        value: adminFormatNumber(
          (newUsers['count'] as num?) ?? 0,
          isEn: isEn,
        ),
        icon: RemixIcons.groupLine,
        gradient: const [AppColors.sun400, Color(0xFFD97706)],
        chip: newDelta >= 0
            ? AdminPill.success(deltaStr)
            : AdminPill.danger(deltaStr),
        metaText: isEn ? 'vs last week' : 'dibanding minggu lalu',
      ),
      _KpiCard(
        label: isEn ? 'Cloud storage' : 'Penyimpanan Cloud',
        value:
            '${adminFormatNumber((cloudStorage['total_gb'] as num?) ?? 0, decimals: 1, isEn: isEn)} GB',
        icon: RemixIcons.cloudLine,
        gradient: const [AppColors.mint500, AppColors.mintDark],
        chip: AdminPill.info(
          '+${adminFormatNumber(addedGb, decimals: 1, isEn: isEn)} GB',
        ),
        metaText: isEn
            ? '$nearFull users near limit'
            : '$nearFull pengguna hampir penuh',
      ),
      _KpiCard(
        label: isEn ? 'Active rooms' : 'Room aktif',
        value: adminFormatNumber(
          (activeRooms['count'] as num?) ?? 0,
          isEn: isEn,
        ),
        icon: RemixIcons.chatSmile2Line,
        gradient: const [AppColors.navy900, AppColors.navy800],
        chip: AdminPill.success(
          isEn ? '+$roomsCreated new' : '+$roomsCreated baru',
        ),
        metaText: isEn
            ? 'of ${adminFormatNumber((activeRooms['total_rooms'] as num?) ?? 0, isEn: true)} rooms'
            : 'dari ${adminFormatNumber((activeRooms['total_rooms'] as num?) ?? 0)} room',
      ),
    ];

    final attentionCard = AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Needs attention' : 'Perlu ditindaklanjuti',
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEn
                          ? 'Accounts and storage requiring review'
                          : 'Pemantauan akun dan kapasitas yang butuh perhatian',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => onNavigateUsers(filter: 'all'),
                child: Text(
                  isEn ? 'Manage users ›' : 'Kelola pengguna ›',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.navy900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (attention.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.mintNotifSoft,
                borderRadius: AppRadius.smAll,
                border: Border.all(color: AppColors.mint500, width: 1.5),
              ),
              child: Row(
                children: [
                  const NotiMascot(
                    expression: NotiExpression.senang,
                    size: 48,
                    decorative: true,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn ? 'All clear!' : 'Semua aman!',
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.mintNotifInk,
                          ),
                        ),
                        Text(
                          isEn
                              ? 'No urgent issues need attention right now.'
                              : 'Tidak ada item yang perlu ditindaklanjuti saat ini.',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            for (int i = 0; i < attention.length; i++) ...[
              _AttentionRow(
                item: attention[i],
                onAction: () {
                  final target = attention[i]['target_tab']?.toString();
                  if (target == 'users') {
                    onNavigateUsers(
                      filter:
                          attention[i]['target_filter']?.toString() ?? 'all',
                    );
                  } else if (target == 'content') {
                    onNavigateContent(
                      attention[i]['target_subtab']?.toString() ?? 'kolaborasi',
                    );
                  }
                },
              ),
              if (i < attention.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );

    final featuresCard = AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'Usage by feature' : 'Penggunaan per fitur',
            style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 2),
          Text(
            isEn
                ? 'Daily activity over the last 7 days'
                : 'Aktivitas harian 7 hari terakhir',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 14),
          if (features.isEmpty)
            Text(
              isEn ? 'No activity recorded yet.' : 'Belum ada aktivitas tercatat.',
              style: AppTextStyles.small,
            )
          else
            for (int i = 0; i < features.length; i++) ...[
              _FeatureSparkRow(feature: features[i], isEn: isEn),
              if (i < features.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final isWide = w >= 880;
        final kpiCols = w >= 920 ? 4 : 2;
        const gap = 14.0;
        final kpiW = ((w - gap * (kpiCols - 1)) / kpiCols).clamp(140.0, 400.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error.isNotEmpty) ...[
              AdminErrorBox(message: error, onRetry: onRetry, isEn: isEn),
              const SizedBox(height: 14),
            ],
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final card in kpiCards) SizedBox(width: kpiW, child: card),
              ],
            ),
            const SizedBox(height: 18),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: attentionCard),
                  const SizedBox(width: 18),
                  Expanded(flex: 5, child: featuresCard),
                ],
              )
            else ...[
              attentionCard,
              const SizedBox(height: 16),
              featuresCard,
            ],
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.gradient,
    required this.metaText,
    this.chip,
  });

  final String label;
  final String value;
  final IconData icon;
  final List<Color> gradient;
  final String metaText;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.line, width: 2),
        boxShadow: AppShadows.card3d,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, size: 15, color: AppColors.surface),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.displayMd.copyWith(
                    color: AppColors.surface,
                    fontSize: 26,
                    height: 1.05,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ?chip,
                Text(
                  metaText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({required this.item, required this.onAction});

  final Map<String, dynamic> item;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final isImportant = item['severity']?.toString() == 'important';
    final badgeLabel = item['badge_label']?.toString() ?? 'Info';
    final title = item['title']?.toString() ?? '';
    final actionLabel = item['action_label']?.toString() ?? 'Lihat';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.systemSoft,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              isImportant
                  ? AdminPill.warning(badgeLabel)
                  : AdminPill.info(badgeLabel),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: AppTextStyles.label.copyWith(fontSize: 13.5),
                ),
              ),
            ],
          ),
          AppButton(
            size: AppButtonSize.sm,
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _FeatureSparkRow extends StatelessWidget {
  const _FeatureSparkRow({required this.feature, required this.isEn});

  final Map<String, dynamic> feature;
  final bool isEn;

  @override
  Widget build(BuildContext context) {
    final key = feature['key']?.toString() ?? '';
    final label = feature['label']?.toString() ?? key;
    final unit = feature['unit']?.toString() ?? '';
    final count = (feature['count_7d'] as num?)?.toInt() ?? 0;
    final series = (feature['daily_series'] as List<dynamic>? ?? const [])
        .map((e) => (e as num?)?.toInt() ?? 0)
        .toList();
    final maxVal = series.fold<int>(1, (a, b) => b > a ? b : a);

    final (IconData icon, Color bg, Color fg) = switch (key) {
      'cloud' => (
          RemixIcons.cloudLine,
          AppColors.amberNotifSoft,
          AppColors.sun400,
        ),
      'kolaborasi' => (
          RemixIcons.chatSmile2Line,
          AppColors.mintNotifSoft,
          AppColors.mint500,
        ),
      _ => (
          RemixIcons.calendarEventLine,
          AppColors.blue100,
          AppColors.blue600,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.systemSoft,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.line, width: 1),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.label.copyWith(fontSize: 14)),
                Text(
                  '${adminFormatNumber(count, isEn: isEn)} $unit',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 30,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final v in series) ...[
                  Container(
                    width: 8,
                    height: v == 0
                        ? 4
                        : (v / maxVal * 26).clamp(6.0, 26.0),
                    decoration: BoxDecoration(
                      color: v == 0 ? AppColors.line : fg,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 3),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
