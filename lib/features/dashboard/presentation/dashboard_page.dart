import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/domain/notification_model.dart';
import '../../notifications/presentation/notifications_controller.dart';
import '../data/dashboard_repository.dart';
import 'widgets/dashboard_panel.dart';

/// Pixel-faithful mobile & responsive port of `Dashboard.jsx` matching
/// `dashboard.png`.
///
/// NOTE: Reads counts exclusively from `GET /api/dashboard-summary` and recent
/// file previews from `GET /api/cloud` via [DashboardRepository]. Does NOT call
/// `/api/kalender` or `/api/kolaborasi` per scope instructions.
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  bool _loading = true;
  String _error = '';
  String _summaryError = '';
  String _cloudError = '';
  int _totalTasks = 0;
  int _totalFiles = 0;
  int _activeRooms = 0;
  List<Map<String, dynamic>> _recentFiles = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final t = AppStrings.of(ref.read(languageProvider));
    setState(() {
      _loading = true;
      _error = '';
      _summaryError = '';
      _cloudError = '';
    });

    final repo = ref.read(dashboardRepositoryProvider);
    final results = await Future.wait<dynamic>([
      repo.fetchSummary().then<dynamic>((r) => r).catchError((Object e) => e),
      repo
          .fetchCloudFiles()
          .then<dynamic>((r) => r)
          .catchError((Object e) => e),
    ]);

    if (!mounted) return;

    final summaryRes = results[0];
    final cloudRes = results[1];
    bool anyOk = false;

    if (summaryRes is Map<String, dynamic>) {
      anyOk = true;
      final rawUser = summaryRes['user'];
      if (rawUser is Map<String, dynamic>) {
        await ref
            .read(authControllerProvider.notifier)
            .updateCachedUser(UserModel.fromJson(rawUser));
      }
      final stats = summaryRes['stats'] as Map<String, dynamic>? ?? const {};
      _totalTasks = (stats['total_tasks'] as num?)?.toInt() ?? 0;
      _totalFiles = (stats['total_files'] as num?)?.toInt() ?? 0;
      _activeRooms = (stats['active_rooms'] as num?)?.toInt() ?? 0;

      final rawNotifs = summaryRes['notifications'];
      if (rawNotifs is List) {
        ref
            .read(notificationsProvider.notifier)
            .setSystemNotifications(
              rawNotifs
                  .whereType<Map<String, dynamic>>()
                  .map(AppNotificationItem.fromSystemJson)
                  .toList(growable: false),
            );
      }
    } else {
      _summaryError = ApiException.messageOf(
        summaryRes,
        fallback: t.dashboardSummaryError,
      );
    }

    if (cloudRes is Map<String, dynamic>) {
      anyOk = true;
      final list = cloudRes['data'];
      if (list is List) {
        _recentFiles = list
            .whereType<Map<String, dynamic>>()
            .take(3)
            .toList(growable: false);
        if (_totalFiles == 0 && list.isNotEmpty) {
          _totalFiles = list.length;
        }
      }
    } else {
      _cloudError = ApiException.messageOf(
        cloudRes,
        fallback: t.dashboardCloudError,
      );
    }

    if (!anyOk) {
      _error = summaryRes is Exception
          ? ApiException.messageOf(summaryRes, fallback: t.dashboardLoadError)
          : t.dashboardLoadError;
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final user = ref.watch(authControllerProvider).user;
    final displayName = (user?.displayName.isNotEmpty == true)
        ? user!.displayName
        : t.dashboardDefaultName;
    final greeting = t.dashboardGreeting(displayName);
    final nameStart = greeting.indexOf(displayName);

    Widget buildTasksPanel({required bool stretch}) => DashboardPanel(
      stretch: stretch,
      headerColor: AppColors.blue600,
      headerFg: AppColors.surface,
      icon: RemixIcons.calendarTodoLine,
      title: t.dashboardTasksTitle,
      statValue: _loading ? '...' : '$_totalTasks',
      statUnit: t.dashboardTasksUnit,
      footerLabel: t.dashboardTasksFooter,
      onFooterTap: () => context.go(AppRoutes.calendar),
      body: _loading
          ? const Center(child: LoadingSpinner(text: ''))
          : _summaryError.isNotEmpty && _totalTasks == 0
          ? PanelErrorBody(
              message: _summaryError,
              retryLabel: t.retry,
              onRetry: _load,
            )
          : _totalTasks == 0
          ? EmptyPanelBody(
              expression: NotiExpression.tidur,
              text: t.dashboardTasksEmpty,
            )
          : SummaryPlaceholderRow(
              icon: RemixIcons.calendarEventLine,
              iconBg: AppColors.blue100,
              iconColor: AppColors.blue600,
              title: t.dashboardTasksCountTitle(_totalTasks),
              subtitle: t.dashboardTasksCountSubtitle,
            ),
    );

    Widget buildCloudPanel({required bool stretch}) => DashboardPanel(
      stretch: stretch,
      headerColor: AppColors.sun400,
      headerFg: AppColors.navy900,
      icon: RemixIcons.cloudLine,
      title: t.dashboardFilesTitle,
      statValue: _loading ? '...' : '$_totalFiles',
      statUnit: t.dashboardFilesUnit,
      footerLabel: t.dashboardFilesFooter,
      onFooterTap: () => context.go(AppRoutes.cloud),
      body: _loading
          ? const Center(child: LoadingSpinner(text: ''))
          : _cloudError.isNotEmpty && _recentFiles.isEmpty
          ? PanelErrorBody(
              message: _cloudError,
              retryLabel: t.retry,
              onRetry: _load,
            )
          : _recentFiles.isEmpty
          ? EmptyPanelBody(
              expression: NotiExpression.bingung,
              text: t.dashboardFilesEmpty,
            )
          : Column(
              children: [
                for (int i = 0; i < _recentFiles.length; i++) ...[
                  DashboardFileRow(file: _recentFiles[i]),
                  if (i < _recentFiles.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
    );

    Widget buildRoomsPanel({required bool stretch}) => DashboardPanel(
      stretch: stretch,
      headerColor: AppColors.mint500,
      headerFg: AppColors.surface,
      icon: RemixIcons.groupLine,
      title: t.dashboardRoomsTitle,
      statValue: _loading ? '...' : '$_activeRooms',
      statUnit: t.dashboardRoomsUnit,
      footerLabel: t.dashboardRoomsFooter,
      onFooterTap: () => context.go(AppRoutes.collaboration),
      body: _loading
          ? const Center(child: LoadingSpinner(text: ''))
          : _summaryError.isNotEmpty && _activeRooms == 0
          ? PanelErrorBody(
              message: _summaryError,
              retryLabel: t.retry,
              onRetry: _load,
            )
          : _activeRooms == 0
          ? EmptyPanelBody(
              expression: NotiExpression.semangat,
              text: t.dashboardRoomsEmpty,
            )
          : SummaryPlaceholderRow(
              icon: RemixIcons.teamLine,
              iconBg: AppColors.mintSoft,
              iconColor: AppColors.mintDark,
              title: t.dashboardRoomsCountTitle(_activeRooms),
              subtitle: t.dashboardRoomsCountSubtitle,
            ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isWide ? 24 : AppSpacing.pagePadding,
                isWide ? 36 : 20,
                isWide ? 24 : AppSpacing.pagePadding,
                isWide ? 48 : 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.blue100,
                      borderRadius: AppRadius.lgAll,
                      border: Border.all(color: AppColors.lineStrong, width: 2),
                      boxShadow: AppShadows.card3d,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg - 2),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -36,
                            right: -32,
                            child: Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surface.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isWide ? 32 : 20,
                              vertical: isWide ? 24 : 20,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text.rich(
                                        TextSpan(
                                          children:
                                              nameStart >= 0 &&
                                                  greeting.endsWith('!')
                                              ? [
                                                  TextSpan(
                                                    text: greeting.substring(
                                                      0,
                                                      nameStart,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: '$displayName\u2060!',
                                                  ),
                                                ]
                                              : [TextSpan(text: greeting)],
                                        ),
                                        style: AppTextStyles.displayMd.copyWith(
                                          fontSize: isWide ? 36 : 24,
                                          height: 1.1,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        t.dashboardSubtitle,
                                        style: AppTextStyles.bodyMuted.copyWith(
                                          fontSize: isWide ? 18 : 14.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                NotiMascot(
                                  size: isWide ? 116 : 60,
                                  expression: NotiExpression.senang,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_error.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.alertErrorBg,
                        borderRadius: AppRadius.mdAll,
                        border: Border.all(color: AppColors.coral500, width: 2),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            RemixIcons.errorWarningLine,
                            color: AppColors.coral500,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error,
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.coralNotifInk,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppButton(
                            size: AppButtonSize.sm,
                            variant: AppButtonVariant.secondary,
                            onPressed: _load,
                            child: Text(t.retry),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: isWide ? 28 : 20),
                  if (isWide)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: buildTasksPanel(stretch: true)),
                          const SizedBox(width: 28),
                          Expanded(child: buildCloudPanel(stretch: true)),
                          const SizedBox(width: 28),
                          Expanded(child: buildRoomsPanel(stretch: true)),
                        ],
                      ),
                    )
                  else ...[
                    buildTasksPanel(stretch: false),
                    const SizedBox(height: 18),
                    buildCloudPanel(stretch: false),
                    const SizedBox(height: 18),
                    buildRoomsPanel(stretch: false),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
