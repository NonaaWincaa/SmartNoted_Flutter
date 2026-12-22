import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../data/admin_repository.dart';
import 'admin_shared.dart';
import 'widgets/admin_content_item_card.dart';

/// Read-only port of `ContentTab.jsx` matching `admin-konten.png`.
/// Queries `GET /api/admin/content/{module}` (kalender, cloud, kolaborasi).
class AdminContentTab extends ConsumerStatefulWidget {
  const AdminContentTab({
    super.key,
    required this.subtab,
    required this.refreshTick,
    required this.onSubtabChange,
    required this.isEn,
  });

  final String subtab;
  final int refreshTick;
  final ValueChanged<String> onSubtabChange;
  final bool isEn;

  @override
  ConsumerState<AdminContentTab> createState() => _AdminContentTabState();
}

class _AdminContentTabState extends ConsumerState<AdminContentTab> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _search = '';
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
    _searchCtrl.addListener(_onSearchChanged);
    Future.microtask(_load);
  }

  @override
  void didUpdateWidget(covariant AdminContentTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.subtab != oldWidget.subtab ||
        widget.refreshTick != oldWidget.refreshTick) {
      if (widget.subtab != oldWidget.subtab) _page = 1;
      _load();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted && _search != _searchCtrl.text.trim()) {
        _search = _searchCtrl.text.trim();
        _page = 1;
        _load();
      }
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final data = await ref
          .read(adminRepositoryProvider)
          .getContent(widget.subtab, page: _page, search: _search);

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
        _error = ApiException.messageOf(e, fallback: s.adminFailedLoadContent);
        _loading = false;
      });
    }
  }

  void _inspectItem(Map<String, dynamic> item) {
    final isEn = widget.isEn;
    final s = AppStrings.of(isEn ? AppLanguage.en : AppLanguage.id);
    final owner = item['owner'] as Map<String, dynamic>?;
    final ownerText = owner != null
        ? '${owner['name'] ?? '-'}${owner['email'] != null ? ' (${owner['email']})' : ''}'
        : '-';

    final rows = <(String, String)>[
      (s.adminTitleLabel, item['title']?.toString() ?? '-'),
      (s.adminOwnerLabel, ownerText),
      if (widget.subtab == 'kalender') ...[
        (s.adminPriorityLabel, _priorityLabel(item['priority']?.toString(), s)),
        (
          s.adminScheduleLabel,
          '${item['date'] ?? '-'}${item['time'] != null ? ' · ${item['time']}' : ''}',
        ),
      ],
      if (widget.subtab == 'cloud') ...[
        (s.adminTypeLabel, item['type']?.toString() ?? '-'),
        (
          s.adminSizeLabel,
          ((item['size_bytes'] as num?)?.toInt() ?? 0) > 0
              ? adminFormatStorage(
                  (item['size_bytes'] as num).toInt(),
                  isEn: isEn,
                )
              : (item['size_label']?.toString() ?? '0 MB'),
        ),
      ],
      if (widget.subtab == 'kolaborasi') ...[
        (s.adminRoomCodeLabel, item['meeting_code']?.toString() ?? '-'),
        (
          s.adminStatusLabel,
          item['is_active'] == true
              ? s.adminStatusActive
              : s.adminStatusInactive,
        ),
        (
          s.adminMembersLabel,
          '${(item['members_count'] as num?)?.toInt() ?? 0}',
        ),
        (
          s.adminLastMessageLabel,
          item['last_message_at'] != null
              ? adminFormatDateTime(
                  item['last_message_at']?.toString(),
                  isEn: isEn,
                )
              : s.adminNoMessages,
        ),
      ],
      (
        s.adminCreatedLabel,
        adminFormatDateTime(item['created_at']?.toString(), isEn: isEn),
      ),
    ];

    showDialog<void>(
      context: context,
      barrierColor: AppColors.modalBackdrop,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: const BorderSide(color: AppColors.navy900, width: 2),
        ),
        title: Row(
          children: [
            const Icon(RemixIcons.eyeLine, color: AppColors.blue600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s.adminMetadataDetails,
                style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(row.$1, style: AppTextStyles.caption),
                        const SizedBox(height: 2),
                        Text(
                          row.$2,
                          style: AppTextStyles.label.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                const Divider(color: AppColors.line),
                Text(s.adminPrivacyNote, style: AppTextStyles.caption),
              ],
            ),
          ),
        ),
        actions: [
          AppButton(
            size: AppButtonSize.sm,
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(s.adminClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;
    final s = AppStrings.of(isEn ? AppLanguage.en : AppLanguage.id);
    final subtabs = <(String key, String label)>[
      ('kalender', isEn ? 'Calendar' : 'Kalender'),
      ('cloud', 'Cloud'),
      ('kolaborasi', isEn ? 'Collaboration' : 'Kolaborasi'),
    ];

    return AppCard(
      padding: AppCardPadding.none,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final st in subtabs)
                      AdminFilterChip(
                        label: st.$2,
                        active: widget.subtab == st.$1,
                        onTap: () => widget.onSubtabChange(st.$1),
                      ),
                    Text(
                      s.adminTotalItems(_total),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _searchCtrl,
                  hintText: s.adminSearchContentHint,
                  prefixIcon: RemixIcons.searchLine,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(child: LoadingSpinner(text: s.adminLoadingContent)),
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
                title: s.adminNoItemsFound,
                description: _search.isNotEmpty
                    ? s.adminTryAnotherSearch
                    : s.adminNoRecordsInModule,
                visual: NotiMascot(
                  expression: _search.isNotEmpty
                      ? NotiExpression.bingung
                      : NotiExpression.tidur,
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
              itemBuilder: (_, idx) {
                final item = _items[idx];
                final p = item['priority']?.toString() ?? 'medium';

                return AdminContentItemCard(
                  item: item,
                  subtab: widget.subtab,
                  onInspect: () => _inspectItem(item),
                  isEn: isEn,
                  formattedDate: adminFormatDateTime(
                    item['created_at']?.toString(),
                    isEn: isEn,
                  ),
                  priorityLabel: _priorityLabel(p, s),
                  activeLabel: item['is_active'] == true
                      ? s.adminStatusActive
                      : s.adminStatusInactive,
                );
              },
            ),
            AdminPaginationBar(
              currentPage: _page,
              lastPage: _lastPage,
              perPage: _perPage,
              total: _total,
              itemLabel: 'item',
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

String _priorityLabel(String? p, AppStrings s) => switch (p) {
  'high' => s.adminPriorityHigh,
  'low' => s.adminPriorityLow,
  _ => s.adminPriorityMedium,
};
