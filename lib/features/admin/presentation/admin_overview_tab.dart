import 'package:flutter/material.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import 'admin_shared.dart';
import 'widgets/admin_overview_widgets.dart';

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
    required this.isEn,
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
    final s = AppStrings.of(isEn ? AppLanguage.en : AppLanguage.id);

    if (loading && data == null) {
      return AppCard(
        padding: AppCardPadding.lg,
        child: Center(child: LoadingSpinner(text: s.adminLoadingOverview)),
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
        title: s.adminNoOverviewData,
        description: s.adminNoOverviewDataDesc,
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
      KpiCard(
        label: s.adminActiveUsers,
        value: adminFormatNumber(
          (activeUsers['count'] as num?) ?? 0,
          isEn: isEn,
        ),
        icon: RemixIcons.userSmileLine,
        gradient: const [AppColors.blue600, AppColors.blue500],
        metaText: s.adminOfTotalRegistered(
          adminFormatNumber(
            (activeUsers['total_users'] as num?) ?? 0,
            isEn: isEn,
          ),
        ),
      ),
      KpiCard(
        label: s.adminNewUsers,
        value: adminFormatNumber((newUsers['count'] as num?) ?? 0, isEn: isEn),
        icon: RemixIcons.groupLine,
        gradient: const [AppColors.sun400, Color(0xFFD97706)],
        chip: newDelta >= 0
            ? AdminPill.success(deltaStr)
            : AdminPill.danger(deltaStr),
        metaText: s.adminVsLastWeek,
      ),
      KpiCard(
        label: s.adminCloudStorage,
        value:
            '${adminFormatNumber((cloudStorage['total_gb'] as num?) ?? 0, decimals: 1, isEn: isEn)} GB',
        icon: RemixIcons.cloudLine,
        gradient: const [AppColors.mint500, AppColors.mintDark],
        chip: AdminPill.info(
          '+${adminFormatNumber(addedGb, decimals: 1, isEn: isEn)} GB',
        ),
        metaText: s.adminUsersNearLimit(nearFull),
      ),
      KpiCard(
        label: s.adminActiveRooms,
        value: adminFormatNumber(
          (activeRooms['count'] as num?) ?? 0,
          isEn: isEn,
        ),
        icon: RemixIcons.chatSmile2Line,
        gradient: const [AppColors.navy900, AppColors.navy800],
        chip: AdminPill.success(s.adminNewRooms(roomsCreated)),
        metaText: s.adminOfTotalRooms(
          adminFormatNumber(
            (activeRooms['total_rooms'] as num?) ?? 0,
            isEn: isEn,
          ),
        ),
      ),
    ];

    final attentionCard = AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, headerConstraints) {
              final titleColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.adminNeedsAttention,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 2),
                  Text(s.adminNeedsAttentionDesc, style: AppTextStyles.caption),
                ],
              );
              final action = TextButton(
                onPressed: () => onNavigateUsers(filter: 'all'),
                child: Text(
                  s.adminManageUsers,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.navy900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
              if (headerConstraints.maxWidth < 480) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [titleColumn, const SizedBox(height: 8), action],
                );
              }
              return Row(
                children: [
                  Expanded(child: titleColumn),
                  action,
                ],
              );
            },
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
                          s.adminAllClear,
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.mintNotifInk,
                          ),
                        ),
                        Text(s.adminAllClearDesc, style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            for (int i = 0; i < attention.length; i++) ...[
              AttentionRow(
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
            s.adminUsageByFeature,
            style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 2),
          Text(s.adminUsageByFeatureDesc, style: AppTextStyles.caption),
          const SizedBox(height: 14),
          if (features.isEmpty)
            Text(s.adminNoActivityYet, style: AppTextStyles.small)
          else
            for (int i = 0; i < features.length; i++) ...[
              FeatureSparkRow(
                feature: features[i],
                formattedCount: adminFormatNumber(
                  (features[i]['count_7d'] as num?)?.toInt() ?? 0,
                  isEn: isEn,
                ),
                unit: features[i]['unit']?.toString() ?? '',
              ),
              if (i < features.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final isWide = w >= 900;
        final kpiCols = w >= 920 ? 4 : 2;
        final gap = w >= 600 ? 16.0 : 14.0;
        final sectionGap = w >= 600 ? 16.0 : 18.0;
        final kpiW = ((w - gap * (kpiCols - 1)) / kpiCols).clamp(120.0, 400.0);
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final kpiHeight =
            236 + (textScale - 1).clamp(0.0, 1.0).toDouble() * 100;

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
                for (final card in kpiCards)
                  SizedBox(width: kpiW, height: kpiHeight, child: card),
              ],
            ),
            SizedBox(height: sectionGap),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: attentionCard),
                  SizedBox(width: sectionGap),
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
