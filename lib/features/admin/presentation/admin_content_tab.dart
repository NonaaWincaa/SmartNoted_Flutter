import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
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
import 'admin_shared.dart';

/// Read-only port of `ContentTab.jsx` matching `admin-konten.png`.
/// Queries `GET /api/admin/content/{module}` (kalender, cloud, kolaborasi).
class AdminContentTab extends ConsumerStatefulWidget {
  const AdminContentTab({
    super.key,
    required this.subtab,
    required this.refreshTick,
    required this.onSubtabChange,
    this.isEn = false,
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
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
        '/admin/content/${widget.subtab}',
        queryParameters: {
          if (_search.isNotEmpty) 'search': _search,
          'page': _page,
          'per_page': 10,
        },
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
              ? 'Failed to load content.'
              : 'Gagal memuat daftar konten.',
        );
        _loading = false;
      });
    }
  }

  void _inspectItem(Map<String, dynamic> item) {
    final isEn = widget.isEn;
    final owner = item['owner'] as Map<String, dynamic>?;
    final ownerText = owner != null
        ? '${owner['name'] ?? '-'}${owner['email'] != null ? ' (${owner['email']})' : ''}'
        : '-';

    final rows = <(String, String)>[
      (isEn ? 'Title' : 'Judul', item['title']?.toString() ?? '-'),
      (isEn ? 'Owner' : 'Pemilik', ownerText),
      if (widget.subtab == 'kalender') ...[
        (
          isEn ? 'Priority' : 'Prioritas',
          _priorityLabel(item['priority']?.toString(), isEn),
        ),
        (
          isEn ? 'Schedule' : 'Jadwal',
          '${item['date'] ?? '-'}${item['time'] != null ? ' · ${item['time']}' : ''}',
        ),
      ],
      if (widget.subtab == 'cloud') ...[
        (isEn ? 'Type' : 'Jenis', item['type']?.toString() ?? '-'),
        (
          isEn ? 'Size' : 'Ukuran',
          ((item['size_bytes'] as num?)?.toInt() ?? 0) > 0
              ? adminFormatStorage(
                  (item['size_bytes'] as num).toInt(),
                  isEn: isEn,
                )
              : (item['size_label']?.toString() ?? '0 MB'),
        ),
      ],
      if (widget.subtab == 'kolaborasi') ...[
        (
          isEn ? 'Room code' : 'Kode room',
          item['meeting_code']?.toString() ?? '-',
        ),
        (
          isEn ? 'Status' : 'Status',
          item['is_active'] == true
              ? (isEn ? 'Active' : 'Aktif')
              : (isEn ? 'Inactive' : 'Nonaktif'),
        ),
        (
          isEn ? 'Members' : 'Anggota',
          '${(item['members_count'] as num?)?.toInt() ?? 0}',
        ),
        (
          isEn ? 'Last message' : 'Pesan terakhir',
          item['last_message_at'] != null
              ? adminFormatDateTime(
                  item['last_message_at']?.toString(),
                  isEn: isEn,
                )
              : (isEn ? 'No messages' : 'Belum ada pesan'),
        ),
      ],
      (
        isEn ? 'Created' : 'Dibuat',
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
                isEn ? 'Metadata Details' : 'Detail Metadata',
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
                Text(
                  isEn
                      ? 'Privacy: task notes and chat messages are never displayed here.'
                      : 'Privasi: isi catatan tugas dan pesan chat tidak ditampilkan di sini.',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ),
        actions: [
          AppButton(
            size: AppButtonSize.sm,
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(isEn ? 'Close' : 'Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final s in subtabs) ...[
                          AdminFilterChip(
                            label: s.$2,
                            active: widget.subtab == s.$1,
                            onTap: () => widget.onSubtabChange(s.$1),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    Text(
                      isEn
                          ? 'Total $_total items (read-only)'
                          : 'Total $_total item (baca saja)',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _searchCtrl,
                  hintText:
                      isEn ? 'Search content...' : 'Cari konten atau pemilik...',
                  prefixIcon: RemixIcons.searchLine,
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
                  text: isEn ? 'Loading content...' : 'Memuat konten...',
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
                title: isEn ? 'No items found' : 'Tidak ada konten',
                description: _search.isNotEmpty
                    ? (isEn
                        ? 'Try another search keyword.'
                        : 'Coba gunakan kata kunci lain.')
                    : (isEn
                        ? 'No records in this module yet.'
                        : 'Belum ada data di modul ini.'),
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
                final title = item['title']?.toString() ?? '-';
                final owner = item['owner'] as Map<String, dynamic>?;
                final ownerName = owner?['name']?.toString() ?? '-';
                final created = adminFormatDateTime(
                  item['created_at']?.toString(),
                  isEn: isEn,
                );
                final icon = widget.subtab == 'cloud'
                    ? RemixIcons.fileTextLine
                    : widget.subtab == 'kolaborasi'
                        ? RemixIcons.chatSmile2Line
                        : RemixIcons.calendarEventLine;

                Widget badge;
                if (widget.subtab == 'kalender') {
                  final p = item['priority']?.toString() ?? 'medium';
                  final lbl = _priorityLabel(p, isEn);
                  badge = p == 'high'
                      ? AdminPill.danger(lbl)
                      : p == 'low'
                          ? AdminPill.muted(lbl)
                          : AdminPill.warning(lbl);
                } else if (widget.subtab == 'cloud') {
                  badge = AdminPill.muted(item['type']?.toString() ?? 'FILE');
                } else {
                  badge = item['is_active'] == true
                      ? AdminPill.success(
                          isEn ? 'Active' : 'Aktif',
                          dotColor: AppColors.mint500,
                        )
                      : AdminPill.muted(
                          isEn ? 'Inactive' : 'Nonaktif',
                          dotColor: AppColors.muted,
                        );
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
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                                badge,
                                Text(created, style: AppTextStyles.caption),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _inspectItem(item),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.lineStrong,
                              width: 1.5,
                            ),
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

String _priorityLabel(String? p, bool isEn) => switch (p) {
      'high' => isEn ? 'High' : 'Tinggi',
      'low' => isEn ? 'Low' : 'Rendah',
      _ => isEn ? 'Medium' : 'Sedang',
    };
