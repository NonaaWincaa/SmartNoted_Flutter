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
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/toast.dart';
import '../../auth/presentation/auth_controller.dart';
import 'admin_shared.dart';

/// Port of `UsersTab.jsx` matching `admin-pengguna.png` (responsive card list
/// on mobile, clean horizontal layout on wide screens).
class AdminUsersTab extends ConsumerStatefulWidget {
  const AdminUsersTab({
    super.key,
    required this.filter,
    required this.refreshTick,
    required this.onFilterChange,
    required this.onMutated,
    this.isEn = false,
  });

  final String filter;
  final int refreshTick;
  final ValueChanged<String> onFilterChange;
  final VoidCallback onMutated;
  final bool isEn;

  @override
  ConsumerState<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends ConsumerState<AdminUsersTab> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _search = '';
  int _page = 1;
  int _lastPage = 1;
  int _perPage = 10;
  int _total = 0;
  int _adminCount = 1;
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String _error = '';
  int? _updatingRoleId;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
    Future.microtask(_load);
  }

  @override
  void didUpdateWidget(covariant AdminUsersTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filter != oldWidget.filter ||
        widget.refreshTick != oldWidget.refreshTick) {
      if (widget.filter != oldWidget.filter) _page = 1;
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
        '/admin/users',
        queryParameters: {
          if (_search.isNotEmpty) 'search': _search,
          'filter': widget.filter,
          'page': _page,
          'per_page': 10,
        },
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      final meta = data['meta'] as Map<String, dynamic>? ?? const {};
      final summary = data['summary'] as Map<String, dynamic>? ?? const {};

      if (!mounted) return;
      setState(() {
        _items = (data['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList();
        _page = (meta['current_page'] as num?)?.toInt() ?? 1;
        _lastPage = (meta['last_page'] as num?)?.toInt() ?? 1;
        _perPage = (meta['per_page'] as num?)?.toInt() ?? 10;
        _total = (meta['total'] as num?)?.toInt() ?? _items.length;
        _adminCount = (summary['admin_count'] as num?)?.toInt() ?? 1;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiException.messageOf(
          e,
          fallback: widget.isEn
              ? 'Failed to load users.'
              : 'Gagal memuat daftar pengguna.',
        );
        _loading = false;
      });
    }
  }

  Future<void> _changeRole(Map<String, dynamic> user, String nextRole) async {
    final currentRole = user['role']?.toString() ?? 'user';
    if (nextRole == currentRole) return;
    final userId = (user['id'] as num?)?.toInt() ?? 0;
    final name = user['name']?.toString() ?? 'pengguna';

    final confirmed = await ConfirmDialog.show(
      context,
      title: widget.isEn ? 'Change User Role' : 'Ubah Peran Pengguna',
      message: widget.isEn
          ? 'Change role of "$name" from $currentRole to $nextRole?'
          : 'Ubah peran "$name" dari $currentRole menjadi $nextRole?',
      confirmLabel: widget.isEn ? 'Change' : 'Ubah Peran',
      icon: RemixIcons.shieldStarLine,
      tone: ConfirmDialogTone.primary,
    );
    if (!confirmed || !mounted) return;

    setState(() => _updatingRoleId = userId);
    try {
      await ref.read(dioProvider).put<dynamic>(
        '/admin/users/$userId/role',
        data: {'role': nextRole},
      );
      if (!mounted) return;
      ref.read(toastProvider.notifier).success(
            widget.isEn
                ? 'Role updated for $name.'
                : 'Peran $name diperbarui ke $nextRole.',
          );
      widget.onMutated();
      _load();
    } catch (e) {
      if (mounted) {
        ref.read(toastProvider.notifier).error(
              ApiException.messageOf(
                e,
                fallback: widget.isEn
                    ? 'Failed to update role.'
                    : 'Gagal memperbarui peran.',
              ),
            );
      }
    } finally {
      if (mounted) setState(() => _updatingRoleId = null);
    }
  }

  Future<void> _deleteUser(Map<String, dynamic> user) async {
    final userId = (user['id'] as num?)?.toInt() ?? 0;
    final name = user['name']?.toString() ?? 'pengguna';

    final confirmed = await ConfirmDialog.show(
      context,
      title: widget.isEn ? 'Delete User' : 'Hapus Pengguna',
      message: widget.isEn
          ? 'Are you sure you want to permanently delete "$name"?'
          : 'Yakin ingin menghapus akun "$name" secara permanen?',
      confirmLabel: widget.isEn ? 'Delete' : 'Hapus',
      icon: RemixIcons.deleteBin6Line,
      tone: ConfirmDialogTone.danger,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(dioProvider).delete<dynamic>('/admin/users/$userId');
      if (!mounted) return;
      ref.read(toastProvider.notifier).success(
            widget.isEn ? '$name deleted.' : 'Pengguna $name berhasil dihapus.',
          );
      if (_items.length == 1 && _page > 1) _page -= 1;
      widget.onMutated();
      _load();
    } catch (e) {
      if (mounted) {
        ref.read(toastProvider.notifier).error(
              ApiException.messageOf(
                e,
                fallback: widget.isEn
                    ? 'Failed to delete user.'
                    : 'Gagal menghapus pengguna.',
              ),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(authControllerProvider).user?.id;
    final isEn = widget.isEn;

    final filters = <(String key, String label)>[
      ('all', isEn ? 'All' : 'Semua'),
      ('admin', 'Admin'),
      ('cloud_near_full', isEn ? 'Cloud near full' : 'Cloud hampir penuh'),
      ('not_started', isEn ? 'Not started' : 'Belum memulai'),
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in filters) ...[
                        AdminFilterChip(
                          label: f.$2,
                          active: widget.filter == f.$1,
                          onTap: () => widget.onFilterChange(f.$1),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _searchCtrl,
                  hintText: isEn
                      ? 'Search name or email...'
                      : 'Cari nama atau email...',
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
                  text: isEn ? 'Loading users...' : 'Memuat pengguna...',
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
                title: isEn ? 'No users found' : 'Pengguna tidak ditemukan',
                description: isEn
                    ? 'Try adjusting the search or filter criteria.'
                    : 'Coba ubah filter atau kata kunci pencarian.',
                actionLabel:
                    widget.filter != 'all' || _search.isNotEmpty
                        ? (isEn ? 'Reset Filter' : 'Reset Filter')
                        : null,
                onAction: widget.filter != 'all' || _search.isNotEmpty
                    ? () {
                        _searchCtrl.clear();
                        _search = '';
                        _page = 1;
                        widget.onFilterChange('all');
                        _load();
                      }
                    : null,
              ),
            )
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(14),
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final u = _items[index];
                final id = (u['id'] as num?)?.toInt() ?? 0;
                final name = u['name']?.toString() ?? '-';
                final email = u['email']?.toString() ?? '';
                final role = u['role']?.toString() ?? 'user';
                final isSelf = currentUserId != null && currentUserId == id;
                final isLastAdmin = role == 'admin' && _adminCount <= 1;
                final locked = isSelf || isLastAdmin;
                final usedBytes = (u['cloud_used_bytes'] as num?)?.toInt() ?? 0;
                final usedPct =
                    ((u['cloud_used_percent'] as num?)?.toDouble() ?? 0)
                        .clamp(0.0, 100.0);
                final nearFull = usedPct >= 90;
                final lastActive = u['last_active_at']?.toString();
                final recent = adminIsRecentlyActive(lastActive);

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelf ? AppColors.blueIce : AppColors.surface,
                    borderRadius: AppRadius.smAll,
                    border: Border.all(
                      color: isSelf ? AppColors.blue500 : AppColors.line,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AdminAvatar(name: name, size: 38),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      name,
                                      style: AppTextStyles.label.copyWith(
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    if (isSelf)
                                      AdminPill.info(isEn ? 'You' : 'Anda'),
                                  ],
                                ),
                                Text(
                                  email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          role == 'admin'
                              ? AdminPill.info('Admin')
                              : AdminPill.muted('User'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEn ? 'LAST ACTIVE' : 'TERAKHIR AKTIF',
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                recent
                                    ? AdminPill.success(
                                        adminFormatRelative(
                                          lastActive,
                                          isEn: isEn,
                                        ),
                                        dotColor: AppColors.mint500,
                                      )
                                    : Text(
                                        adminFormatRelative(
                                          lastActive,
                                          isEn: isEn,
                                        ),
                                        style: AppTextStyles.small.copyWith(
                                          fontSize: 13,
                                        ),
                                      ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'CLOUD',
                                      style: AppTextStyles.caption.copyWith(
                                        fontSize: 10,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    Text(
                                      adminFormatStorage(
                                        usedBytes,
                                        isEn: isEn,
                                      ),
                                      style: AppTextStyles.caption.copyWith(
                                        color: nearFull
                                            ? AppColors.coralNotifInk
                                            : AppColors.navy900,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                ClipRRect(
                                  borderRadius: AppRadius.pillAll,
                                  child: Container(
                                    height: 6,
                                    color: AppColors.line,
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        widthFactor: (usedPct / 100)
                                            .clamp(0.0, 1.0),
                                        child: Container(
                                          color: nearFull
                                              ? AppColors.coral500
                                              : AppColors.blue600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isEn ? 'Role:' : 'Peran:',
                                style: AppTextStyles.caption,
                              ),
                              const SizedBox(width: 8),
                              Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: locked
                                      ? AppColors.systemSoft
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.lineStrong,
                                    width: 1.5,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: role,
                                    isDense: true,
                                    style: AppTextStyles.label.copyWith(
                                      fontSize: 13,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'user',
                                        child: Text('User'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'admin',
                                        child: Text('Admin'),
                                      ),
                                    ],
                                    onChanged: (locked || _updatingRoleId == id)
                                        ? null
                                        : (val) {
                                            if (val != null) {
                                              _changeRole(u, val);
                                            }
                                          },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          AppButton(
                            size: AppButtonSize.sm,
                            variant: AppButtonVariant.danger,
                            onPressed: locked ? null : () => _deleteUser(u),
                            child: Text(isEn ? 'Delete' : 'Hapus'),
                          ),
                        ],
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
              itemLabel: isEn ? 'users' : 'pengguna',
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
