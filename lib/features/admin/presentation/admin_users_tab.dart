import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/toast.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/admin_repository.dart';
import 'admin_shared.dart';
import 'widgets/admin_user_card.dart';

/// Port of `UsersTab.jsx` matching `admin-pengguna.png` (responsive card list
/// on mobile, clean horizontal layout on wide screens).
class AdminUsersTab extends ConsumerStatefulWidget {
  const AdminUsersTab({
    super.key,
    required this.filter,
    required this.refreshTick,
    required this.onFilterChange,
    required this.onMutated,
    required this.isEn,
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
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final data = await ref
          .read(adminRepositoryProvider)
          .getUsers(page: _page, search: _search, filter: widget.filter);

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
      final s = AppStrings.of(widget.isEn ? AppLanguage.en : AppLanguage.id);
      setState(() {
        _error = ApiException.messageOf(e, fallback: s.adminFailedLoadUsers);
        _loading = false;
      });
    }
  }

  Future<void> _changeRole(Map<String, dynamic> user, String nextRole) async {
    final s = AppStrings.of(widget.isEn ? AppLanguage.en : AppLanguage.id);
    final currentRole = user['role']?.toString() ?? 'user';
    if (nextRole == currentRole) return;
    final userId = (user['id'] as num?)?.toInt() ?? 0;
    final name = user['name']?.toString() ?? 'pengguna';

    final confirmed = await ConfirmDialog.show(
      context,
      title: s.adminChangeRoleTitle,
      message: s.adminChangeRoleConfirm(name, currentRole, nextRole),
      confirmLabel: s.adminChangeRoleSubmit,
      icon: RemixIcons.shieldStarLine,
      tone: ConfirmDialogTone.primary,
    );
    if (!confirmed || !mounted) return;

    setState(() => _updatingRoleId = userId);
    try {
      await ref.read(adminRepositoryProvider).updateUserRole(userId, nextRole);
      if (!mounted) return;
      ref
          .read(toastProvider.notifier)
          .success(s.adminRoleUpdated(name, nextRole));
      widget.onMutated();
      _load();
    } catch (e) {
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .error(
              ApiException.messageOf(e, fallback: s.adminFailedUpdateRole),
            );
      }
    } finally {
      if (mounted) setState(() => _updatingRoleId = null);
    }
  }

  Future<void> _deleteUser(Map<String, dynamic> user) async {
    final s = AppStrings.of(widget.isEn ? AppLanguage.en : AppLanguage.id);
    final userId = (user['id'] as num?)?.toInt() ?? 0;
    final name = user['name']?.toString() ?? 'pengguna';

    final confirmed = await ConfirmDialog.show(
      context,
      title: s.adminDeleteUserTitle,
      message: s.adminDeleteUserConfirm(name),
      confirmLabel: s.adminDelete,
      icon: RemixIcons.deleteBin6Line,
      tone: ConfirmDialogTone.danger,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(adminRepositoryProvider).deleteUser(userId);
      if (!mounted) return;
      ref.read(toastProvider.notifier).success(s.adminUserDeleted(name));
      if (_items.length == 1 && _page > 1) _page -= 1;
      widget.onMutated();
      _load();
    } catch (e) {
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .error(
              ApiException.messageOf(e, fallback: s.adminFailedDeleteUser),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(authControllerProvider).user?.id;
    final isEn = widget.isEn;
    final s = AppStrings.of(isEn ? AppLanguage.en : AppLanguage.id);

    final filters = <(String key, String label)>[
      ('all', s.adminFilterAll),
      ('admin', s.adminFilterAdmin),
      ('cloud_near_full', s.adminFilterCloudNearFull),
      ('not_started', s.adminFilterNotStarted),
    ];
    final searchField = AppTextField(
      controller: _searchCtrl,
      hintText: s.adminSearchUsersHint,
      prefixIcon: RemixIcons.searchLine,
      compact: MediaQuery.sizeOf(context).width >= 600,
    );
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 900;
    final isLargeScreen = screenWidth >= 600;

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
                LayoutBuilder(
                  builder: (context, filterConstraints) {
                    if (isDesktop) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      for (
                                        int i = 0;
                                        i < filters.length;
                                        i++
                                      ) ...[
                                        AdminFilterChip(
                                          label: filters[i].$2,
                                          active:
                                              widget.filter == filters[i].$1,
                                          onTap: () => widget.onFilterChange(
                                            filters[i].$1,
                                          ),
                                        ),
                                        if (i < filters.length - 1)
                                          const SizedBox(width: 8),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: filterConstraints.maxWidth >= 1000
                                ? 360
                                : 320,
                            child: searchField,
                          ),
                        ],
                      );
                    }
                    if (isLargeScreen) {
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final filter in filters)
                            SizedBox(
                              height: 44,
                              child: Center(
                                widthFactor: 1,
                                child: AdminFilterChip(
                                  label: filter.$2,
                                  active: widget.filter == filter.$1,
                                  onTap: () => widget.onFilterChange(filter.$1),
                                ),
                              ),
                            ),
                        ],
                      );
                    }
                    final cols = filterConstraints.maxWidth >= 480 ? 4 : 2;
                    final chipWidth =
                        (filterConstraints.maxWidth - 8 * (cols - 1)) / cols;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (int i = 0; i < filters.length; i++)
                          SizedBox(
                            width:
                                i == filters.length - 1 && filters.length.isOdd
                                ? cols == 2
                                      ? filterConstraints.maxWidth
                                      : chipWidth
                                : chipWidth,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: AdminFilterChip(
                                label: filters[i].$2,
                                active: widget.filter == filters[i].$1,
                                onTap: () =>
                                    widget.onFilterChange(filters[i].$1),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                if (!isDesktop) ...[const SizedBox(height: 12), searchField],
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(child: LoadingSpinner(text: s.adminLoadingUsers)),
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
                title: s.adminNoUsersFound,
                description: s.adminNoUsersFoundDesc,
                actionLabel: widget.filter != 'all' || _search.isNotEmpty
                    ? s.adminResetFilter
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
              padding: EdgeInsets.symmetric(
                horizontal: isLargeScreen ? 16 : 14,
                vertical: 14,
              ),
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final u = _items[index];
                final id = (u['id'] as num?)?.toInt() ?? 0;
                final role = u['role']?.toString() ?? 'user';
                final isSelf = currentUserId != null && currentUserId == id;
                final isLastAdmin = role == 'admin' && _adminCount <= 1;
                final lastActive = u['last_active_at']?.toString();
                final usedBytes = (u['cloud_used_bytes'] as num?)?.toInt() ?? 0;

                return AdminUserCard(
                  user: u,
                  isSelf: isSelf,
                  isLastAdmin: isLastAdmin,
                  isUpdating: _updatingRoleId == id,
                  isEn: isEn,
                  onRoleChange: (next) => _changeRole(u, next),
                  onDelete: () => _deleteUser(u),
                  youLabel: s.adminYouLabel,
                  lastActiveLabel: s.adminLastActiveLabel,
                  roleLabel: s.adminRoleLabel,
                  deleteLabel: s.adminDelete,
                  formattedLastActive: adminFormatRelative(
                    lastActive,
                    isEn: isEn,
                  ),
                  isRecentlyActive: adminIsRecentlyActive(lastActive),
                  formattedStorage: adminFormatStorage(usedBytes, isEn: isEn),
                );
              },
            ),
            AdminPaginationBar(
              currentPage: _page,
              lastPage: _lastPage,
              perPage: _perPage,
              total: _total,
              itemLabel: s.adminUsersItemLabel,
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
