import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_badge.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/noti_mascot.dart';
import 'admin_content_tab.dart';
import 'admin_logs_tab.dart';
import 'admin_messages_tab.dart';
import 'admin_overview_tab.dart';
import 'admin_users_tab.dart';

/// Pixel-faithful mobile & responsive port of `AdminDashboard.jsx` matching
/// `admin-ringkasan.png`, `admin-pengguna.png`, `admin-konten.png`,
/// `admin-pesan.png`, and `admin-log.png`.
class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  String _activeTab = 'ringkasan';
  String _usersFilter = 'all';
  String _contentSubtab = 'kalender';
  int _refreshTick = 0;

  Map<String, dynamic>? _overviewData;
  bool _overviewLoading = true;
  String _overviewError = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadOverview);
  }

  Future<void> _loadOverview() async {
    setState(() {
      _overviewLoading = true;
      _overviewError = '';
    });

    try {
      final res = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>('/admin/overview');
      if (!mounted) return;
      setState(() {
        _overviewData = res.data?['data'] as Map<String, dynamic>?;
        _overviewLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final isEn = ref.read(languageProvider) == AppLanguage.en;
      setState(() {
        _overviewError = ApiException.messageOf(
          e,
          fallback: isEn
              ? 'Failed to load admin overview.'
              : 'Gagal memuat ringkasan admin.',
        );
        _overviewLoading = false;
      });
    }
  }

  void _onMutated() {
    _loadOverview();
    setState(() => _refreshTick += 1);
  }

  void _onManualRefresh() {
    if (_activeTab == 'ringkasan') {
      _loadOverview();
    } else {
      setState(() => _refreshTick += 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = ref.watch(languageProvider) == AppLanguage.en;
    final attentionCount =
        (_overviewData?['attention'] as List<dynamic>? ?? const []).length;

    final tabs = <(String key, String label, IconData icon)>[
      ('ringkasan', isEn ? 'Overview' : 'Ringkasan', RemixIcons.dashboardLine),
      ('pengguna', isEn ? 'Users' : 'Pengguna', RemixIcons.groupLine),
      ('konten', isEn ? 'Content' : 'Konten', RemixIcons.folder3Line),
      (
        'pesan',
        isEn ? 'Admin Messages' : 'Pesan Admin',
        RemixIcons.sendPlane2Line,
      ),
      ('log', isEn ? 'Activity Log' : 'Log aktivitas', RemixIcons.fileTextLine),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 880;
        final hPad = isWide ? 24.0 : AppSpacing.pagePadding;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, isWide ? 28 : 20, hPad, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Console Card
                  AppCard(
                    backgroundColor: AppColors.blueIce,
                    borderColor: AppColors.lineStrong,
                    padding: AppCardPadding.md,
                    child: isWide
                        ? Row(
                            children: [
                              Expanded(child: _buildHeaderInfo(isEn)),
                              const SizedBox(width: 16),
                              const NotiMascot(
                                expression: NotiExpression.semangat,
                                size: 64,
                              ),
                              const SizedBox(width: 12),
                              _PeriodBadge(isEn: isEn),
                              const SizedBox(width: 8),
                              AppButton(
                                size: AppButtonSize.sm,
                                variant: AppButtonVariant.secondary,
                                icon: RemixIcons.refreshLine,
                                onPressed: _onManualRefresh,
                                child: Text(isEn ? 'Refresh' : 'Muat ulang'),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _buildHeaderInfo(isEn)),
                                  const SizedBox(width: 8),
                                  const NotiMascot(
                                    expression: NotiExpression.semangat,
                                    size: 56,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _PeriodBadge(isEn: isEn),
                                  AppButton(
                                    size: AppButtonSize.sm,
                                    variant: AppButtonVariant.secondary,
                                    icon: RemixIcons.refreshLine,
                                    onPressed: _onManualRefresh,
                                    child: Text(isEn ? 'Refresh' : 'Muat ulang'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 16),

                  // Scrollable 5-Tab Bar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final t in tabs) ...[
                          _AdminTabPill(
                            label: t.$2,
                            icon: t.$3,
                            active: _activeTab == t.$1,
                            badgeCount: t.$1 == 'ringkasan' ? attentionCount : 0,
                            onTap: () => setState(() => _activeTab = t.$1),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Active Tab Content
                  switch (_activeTab) {
                    'pengguna' => AdminUsersTab(
                        filter: _usersFilter,
                        refreshTick: _refreshTick,
                        isEn: isEn,
                        onFilterChange: (next) =>
                            setState(() => _usersFilter = next),
                        onMutated: _onMutated,
                      ),
                    'konten' => AdminContentTab(
                        subtab: _contentSubtab,
                        refreshTick: _refreshTick,
                        isEn: isEn,
                        onSubtabChange: (next) =>
                            setState(() => _contentSubtab = next),
                      ),
                    'pesan' => AdminMessagesTab(
                        refreshTick: _refreshTick,
                        isEn: isEn,
                        onMutated: _onMutated,
                      ),
                    'log' => AdminLogsTab(
                        refreshTick: _refreshTick,
                        isEn: isEn,
                      ),
                    _ => AdminOverviewTab(
                        data: _overviewData,
                        loading: _overviewLoading,
                        error: _overviewError,
                        isEn: isEn,
                        onRetry: _loadOverview,
                        onNavigateUsers: ({filter = 'all'}) => setState(() {
                          _usersFilter = filter;
                          _activeTab = 'pengguna';
                        }),
                        onNavigateContent: (subtab) => setState(() {
                          _contentSubtab = subtab;
                          _activeTab = 'konten';
                        }),
                      ),
                  },
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderInfo(bool isEn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBadge(
          label: isEn ? 'ADMIN CONSOLE' : 'KONSOL ADMINISTRASI',
          icon: RemixIcons.shieldStarLine,
          backgroundColor: AppColors.surface,
          textColor: AppColors.navy900,
          borderColor: AppColors.navy900,
          fontSize: 11,
        ),
        const SizedBox(height: 8),
        Text(
          isEn ? 'Admin Panel' : 'Panel Admin',
          style: AppTextStyles.displayMd.copyWith(fontSize: 28),
        ),
        const SizedBox(height: 4),
        Text(
          isEn
              ? 'Monitor key usage stats, follow up on issues, and manage users.'
              : 'Pantau statistik penggunaan utama, tindak lanjut masalah, dan kelola pengguna.',
          style: AppTextStyles.bodyMuted.copyWith(fontSize: 14),
        ),
      ],
    );
  }
}

class _PeriodBadge extends StatelessWidget {
  const _PeriodBadge({required this.isEn});
  final bool isEn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: AppColors.lineStrong, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            RemixIcons.calendarEventLine,
            size: 15,
            color: AppColors.navy900,
          ),
          const SizedBox(width: 6),
          Text(
            isEn ? 'Last 7 days' : '7 hari terakhir',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.navy900,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTabPill extends StatelessWidget {
  const _AdminTabPill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.pillAll,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 42),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.navy800 : AppColors.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(
            color: active ? AppColors.navy900 : AppColors.lineStrong,
            width: 2,
          ),
          boxShadow: AppShadows.hardOffset(
            active ? AppColors.navy900 : AppColors.line,
            active ? 3 : 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? AppColors.surface : AppColors.navy900,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: AppTextStyles.label.copyWith(
                fontSize: 13.5,
                color: active ? AppColors.surface : AppColors.navy900,
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: const BoxDecoration(
                  color: AppColors.sun400,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badgeCount',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.navy900,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
