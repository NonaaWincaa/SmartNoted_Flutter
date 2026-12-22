import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../data/admin_repository.dart';
import 'admin_shared.dart';
import 'widgets/admin_log_card.dart';

/// Port of `LogsTab.jsx` matching `admin-log.png`.
/// Queries `GET /api/admin/logs`.
class AdminLogsTab extends ConsumerStatefulWidget {
  const AdminLogsTab({
    super.key,
    required this.refreshTick,
    required this.isEn,
  });

  final int refreshTick;
  final bool isEn;

  @override
  ConsumerState<AdminLogsTab> createState() => _AdminLogsTabState();
}

class _AdminLogsTabState extends ConsumerState<AdminLogsTab> {
  int _page = 1;
  int _lastPage = 1;
  int _perPage = 10;
  int _total = 0;
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void didUpdateWidget(covariant AdminLogsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _load();
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final data = await ref.read(adminRepositoryProvider).getLogs(page: _page);
      final meta = data['meta'] as Map<String, dynamic>? ?? const {};

      if (!mounted) return;
      setState(() {
        _items = (data['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList();
        _page = (meta['current_page'] as num?)?.toInt() ?? 1;
        _lastPage = (meta['last_page'] as num?)?.toInt() ?? 1;
        _perPage = (meta['per_page'] as num?)?.toInt() ?? 10;
        _total = (meta['total'] as num?)?.toInt() ?? _items.length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final s = AppStrings.of(widget.isEn ? AppLanguage.en : AppLanguage.id);
      setState(() {
        _error = ApiException.messageOf(e, fallback: s.adminFailedLoadLogs);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;
    final s = AppStrings.of(isEn ? AppLanguage.en : AppLanguage.id);

    return AppCard(
      padding: AppCardPadding.none,
      child: Column(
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
                        s.adminActionHistoryTitle,
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.adminActionHistoryDesc,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                if (MediaQuery.sizeOf(context).width >= 600)
                  const SizedBox(width: 16),
                Text(s.adminTotalRecords(_total), style: AppTextStyles.caption),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(child: LoadingSpinner(text: s.adminLoadingLogs)),
            )
          else if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: AdminErrorBox(message: _error, onRetry: _load, isEn: isEn),
            )
          else if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: EmptyState(
                title: s.adminNoLogsYet,
                description: s.adminNoLogsYetDesc,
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
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final log = _items[i];
                final action = log['action']?.toString() ?? '';
                final actionLabel = _actionLabel(
                  action,
                  log['action_label']?.toString(),
                  s,
                );

                return AdminLogCard(
                  log: log,
                  isEn: isEn,
                  actionLabel: actionLabel,
                  formattedDate: adminFormatDateTime(
                    log['created_at']?.toString(),
                    isEn: isEn,
                  ),
                  byLabel: s.adminByLabel(
                    log['admin_name']?.toString() ?? 'Admin',
                  ),
                  recipientsLabel: s.adminRecipientsLabel,
                );
              },
            ),
            AdminPaginationBar(
              currentPage: _page,
              lastPage: _lastPage,
              perPage: _perPage,
              total: _total,
              itemLabel: s.adminLogsItemLabel,
              isEn: isEn,
              onPageChange: (next) {
                _page = next;
                _load();
              },
            ),
          ],
        ],
      ),
    );
  }
}

String _actionLabel(String action, String? fallback, AppStrings s) =>
    switch (action) {
      'update_role' => s.adminActionUpdateRole,
      'delete_user' => s.adminActionDeleteUser,
      'send_announcement' => s.adminActionSendMessage,
      'revoke_announcement' => s.adminActionRevokeMessage,
      _ => fallback ?? action,
    };
