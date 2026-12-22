import 'package:flutter/material.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_spinner.dart';
import '../../../../shared/widgets/noti_mascot.dart';
import '../admin_shared.dart';
import 'admin_message_widgets.dart';

class AdminMessageHistoryList extends StatelessWidget {
  const AdminMessageHistoryList({
    super.key,
    required this.s,
    required this.isEn,
    required this.loading,
    required this.error,
    required this.items,
    required this.total,
    required this.page,
    required this.lastPage,
    required this.perPage,
    required this.onRetry,
    required this.onRevoke,
    required this.onPageChange,
    required this.typeMeta,
    required this.typeLabel,
  });

  final AppStrings s;
  final bool isEn;
  final bool loading;
  final String error;
  final List<Map<String, dynamic>> items;
  final int total;
  final int page;
  final int lastPage;
  final int perPage;
  final VoidCallback onRetry;
  final ValueChanged<Map<String, dynamic>> onRevoke;
  final ValueChanged<int> onPageChange;
  final (IconData, Color, Color, Color) Function(String, bool) typeMeta;
  final String Function(String, bool) typeLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.adminMessageHistoryTitle,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                    ),
                    Text(
                      s.adminMessageHistoryDesc,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Text(
                s.adminTotalMessages(total),
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.line),
        if (loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: LoadingSpinner(
                text: s.adminLoadingHistory,
              ),
            ),
          )
        else if (error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: AdminErrorBox(
              message: error,
              onRetry: onRetry,
              isEn: isEn,
            ),
          )
        else if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: EmptyState(
              title: s.adminNoMessagesSentYet,
              description: s.adminNoMessagesSentYetDesc,
              visual: const NotiMascot(
                expression: NotiExpression.tidur,
                size: 64,
                decorative: true,
              ),
            ),
          )
        else ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(14),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final row = items[i];
              final status = row['status']?.toString() ?? 'active';
              final rowType = row['type']?.toString() ?? 'pengumuman';
              final rowLevel = row['level']?.toString() ?? 'info';
              final statusPill = switch (status) {
                'active' => AdminPill.success(s.adminStatusActive),
                'revoked' => AdminPill.danger(isEn ? 'Revoked' : 'Ditarik'),
                _ => AdminPill.muted(isEn ? 'Expired' : 'Kedaluwarsa'),
              };

              return AdminMessageHistoryCard(
                row: row,
                onRevoke: () => onRevoke(row),
                isEn: isEn,
                typeLabel: typeLabel(rowType, isEn),
                statusPill: statusPill,
                readStats: s.adminReadStats(
                  (row['read_count'] as num?)?.toInt() ?? 0,
                  (row['recipients_count'] as num?)?.toInt() ?? 0,
                ),
                formattedDate: adminFormatDateTime(
                  row['created_at']?.toString(),
                  isEn: isEn,
                ),
                isImportant: rowLevel == 'penting',
                typeIcon: typeMeta(rowType, isEn).$1,
                typeAccent: typeMeta(rowType, isEn).$2,
                typeSoft: typeMeta(rowType, isEn).$3,
                typeInk: typeMeta(rowType, isEn).$4,
                revokeLabel: s.adminRevoke,
              );
            },
          ),
          AdminPaginationBar(
            currentPage: page,
            lastPage: lastPage,
            perPage: perPage,
            total: total,
            itemLabel: s.adminMessagesItemLabel,
            isEn: isEn,
            onPageChange: onPageChange,
          ),
        ],
      ],
    );
  }
}
