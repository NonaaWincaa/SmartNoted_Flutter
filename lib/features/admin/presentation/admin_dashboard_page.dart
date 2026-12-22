import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_badge.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../data/admin_repository.dart';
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
    if (!mounted) return;
    setState(() {
      _overviewLoading = true;
      _overviewError = '';
    });

    try {
      final data = await ref.read(adminRepositoryProvider).getOverview();
      if (!mounted) return;
      setState(() {
        _overviewData = data;
        _overviewLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final isEn = ref.read(languageProvider) == AppLanguage.en;
      final s = AppStrings.of(isEn ? AppLanguage.en : AppLanguage.id);
      setState(() {
        _overviewError = ApiException.messageOf(
          e,
          fallback: s.adminFailedLoadOverview,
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
    final lang = ref.watch(languageProvider);
    final isEn = lang == AppLanguage.en;
    final s = AppStrings.of(lang);
    final attentionCount =
        (_overviewData?['attention'] as List<dynamic>? ?? const []).length;

    final tabs = <(String key, String label, IconData icon)>[
      ('ringkasan', s.adminTabOverview, RemixIcons.dashboardLine),
      ('pengguna', s.adminTabUsers, RemixIcons.groupLine),
      ('konten', s.adminTabContent, RemixIcons.folder3Line),
      ('pesan', s.adminTabMessages, RemixIcons.sendPlane2Line),
      ('log', s.adminTabLogs, RemixIcons.fileTextLine),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final isDesktop = constraints.maxWidth >= 900;
        final isLargeScreen = constraints.maxWidth >= 600;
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
                              Expanded(child: _buildHeaderInfo(s)),
                              const SizedBox(width: 16),
                              const NotiMascot(
                                expression: NotiExpression.semangat,
                                size: 64,
                              ),
                              const SizedBox(width: 12),
                              _PeriodBadge(label: s.adminLast7Days),
                              const SizedBox(width: 8),
                              AppButton(
                                size: AppButtonSize.sm,
                                variant: AppButtonVariant.secondary,
                                icon: RemixIcons.refreshLine,
                                onPressed: _onManualRefresh,
                                child: Text(s.adminRefresh),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _buildHeaderInfo(s)),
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
                                  _PeriodBadge(label: s.adminLast7Days),
                                  AppButton(
                                    size: AppButtonSize.sm,
                                    variant: AppButtonVariant.secondary,
                                    icon: RemixIcons.refreshLine,
                                    onPressed: _onManualRefresh,
                                    child: Text(s.adminRefresh),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  SizedBox(height: isLargeScreen ? 24 : 16),

                  LayoutBuilder(
                    builder: (context, tabConstraints) {
                      if (isLargeScreen) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (int i = 0; i < tabs.length; i++) ...[
                                _AdminTabPill(
                                  label: tabs[i].$2,
                                  icon: tabs[i].$3,
                                  active: _activeTab == tabs[i].$1,
                                  badgeCount: tabs[i].$1 == 'ringkasan'
                                      ? attentionCount
                                      : 0,
                                  isLargeScreen: true,
                                  onTap: () =>
                                      setState(() => _activeTab = tabs[i].$1),
                                ),
                                if (i < tabs.length - 1)
                                  const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        );
                      }
                      final tabWidth = (tabConstraints.maxWidth - 8) / 2;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (int i = 0; i < tabs.length; i++)
                            SizedBox(
                              width: i == tabs.length - 1 && tabs.length.isOdd
                                  ? tabConstraints.maxWidth
                                  : tabWidth,
                              height: 48,
                              child: _AdminTabPill(
                                label: tabs[i].$2,
                                icon: tabs[i].$3,
                                active: _activeTab == tabs[i].$1,
                                badgeCount: tabs[i].$1 == 'ringkasan'
                                    ? attentionCount
                                    : 0,
                                isLargeScreen: false,
                                onTap: () =>
                                    setState(() => _activeTab = tabs[i].$1),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: isLargeScreen ? 24 : 18),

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
                      isDesktop: isDesktop,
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

  Widget _buildHeaderInfo(AppStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBadge(
          label: s.adminConsoleBadge,
          icon: RemixIcons.shieldStarLine,
          backgroundColor: AppColors.surface,
          textColor: AppColors.navy900,
          borderColor: AppColors.navy900,
          fontSize: 11,
        ),
        const SizedBox(height: 8),
        Text(
          s.adminPanelTitle,
          style: AppTextStyles.displayMd.copyWith(fontSize: 28),
        ),
        const SizedBox(height: 4),
        Text(
          s.adminPanelDesc,
          style: AppTextStyles.bodyMuted.copyWith(fontSize: 14),
        ),
      ],
    );
  }
}

class _PeriodBadge extends StatelessWidget {
  const _PeriodBadge({required this.label});
  final String label;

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
            label,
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
    required this.isLargeScreen,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final bool isLargeScreen;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.pillAll,
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: isLargeScreen ? 44 : 42),
        padding: EdgeInsets.symmetric(
          horizontal: isLargeScreen ? 20 : 8,
          vertical: isLargeScreen ? 8 : 6,
        ),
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
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? AppColors.surface : AppColors.navy900,
              ),
              SizedBox(width: isLargeScreen ? 8 : 7),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.left,
                  maxLines: isLargeScreen ? 1 : 2,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 12.5,
                    height: 1.1,
                    color: active ? AppColors.surface : AppColors.navy900,
                  ),
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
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
      ),
    );
  }
}
