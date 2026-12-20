import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import 'admin_shared.dart';

/// Port of `LogsTab.jsx` matching `admin-log.png`.
/// Queries `GET /api/admin/logs`.
class AdminLogsTab extends ConsumerStatefulWidget {
  const AdminLogsTab({
    super.key,
    required this.refreshTick,
    this.isEn = false,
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
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
        '/admin/logs',
        queryParameters: {'page': _page, 'per_page': 10},
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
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
      setState(() {
        _error = ApiException.messageOf(
          e,
          fallback: widget.isEn
              ? 'Failed to load activity logs.'
              : 'Gagal memuat log aktivitas.',
        );
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;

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
                        isEn ? 'Admin Action History' : 'Riwayat Tindakan Admin',
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isEn
                            ? 'Audit log of role changes, deletions, and announcements'
                            : 'Audit perubahan peran, penghapusan akun, dan pesan admin',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                Text(
                  isEn ? 'Total $_total records' : 'Total $_total catatan',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: LoadingSpinner(
                  text: isEn ? 'Loading logs...' : 'Memuat log...',
                ),
              ),
            )
          else if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: AdminErrorBox(
                message: _error,
                onRetry: _load,
                isEn: isEn,
              ),
            )
          else if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: EmptyState(
                title: isEn ? 'No logs yet' : 'Belum ada log aktivitas',
                description: isEn
                    ? 'Admin actions will be recorded automatically here.'
                    : 'Tindakan admin akan tercatat otomatis di sini.',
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
                  isEn,
                );
                final meta = log['meta'] as Map<String, dynamic>? ?? const {};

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
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          action == 'delete_user'
                              ? AdminPill.danger(actionLabel)
                              : AdminPill.info(actionLabel),
                          Text(
                            adminFormatDateTime(
                              log['created_at']?.toString(),
                              isEn: isEn,
                            ),
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        log['target_name']?.toString() ?? '-',
                        style: AppTextStyles.label.copyWith(fontSize: 14.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${isEn ? 'By' : 'Oleh'}: ${log['admin_name'] ?? 'Admin'}',
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 6),
                      if (action == 'update_role')
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AdminPill.muted(meta['old_role']?.toString() ?? '-'),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Icon(
                                RemixIcons.arrowRightLine,
                                size: 14,
                                color: AppColors.muted,
                              ),
                            ),
                            AdminPill.info(meta['new_role']?.toString() ?? '-'),
                          ],
                        )
                      else if (action == 'delete_user')
                        Text(
                          '${meta['role'] ?? '-'} · ${meta['target_email'] ?? ''}',
                          style: AppTextStyles.caption,
                        )
                      else if (action == 'send_announcement' ||
                          action == 'revoke_announcement')
                        Text(
                          '${meta['type'] ?? '-'} · ${meta['recipients_count'] ?? 0} ${isEn ? 'recipients' : 'penerima'}',
                          style: AppTextStyles.caption,
                        ),
                    ],
                  ),
                );
              },
            ),
            AdminPaginationBar(
              currentPage: _page,
              lastPage: _lastPage,
              perPage: _perPage,
              total: _total,
              itemLabel: isEn ? 'records' : 'catatan',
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

String _actionLabel(String action, String? fallback, bool isEn) =>
    switch (action) {
      'update_role' => isEn ? 'Update role' : 'Ubah peran',
      'delete_user' => isEn ? 'Delete user' : 'Hapus pengguna',
      'send_announcement' => isEn ? 'Send message' : 'Kirim pesan',
      'revoke_announcement' => isEn ? 'Revoke message' : 'Tarik pesan',
      _ => fallback ?? action,
    };
