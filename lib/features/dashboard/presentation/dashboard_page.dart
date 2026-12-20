import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/domain/notification_model.dart';
import '../../notifications/presentation/notifications_controller.dart';

/// Pixel-faithful mobile & responsive port of `Dashboard.jsx` matching
/// `dashboard.png`.
///
/// NOTE: Reads counts exclusively from `GET /api/dashboard-summary` and recent
/// file previews from `GET /api/cloud`. Does NOT call `/api/kalender` or
/// `/api/kolaborasi` per scope instructions.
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

    final dio = ref.read(dioProvider);
    final results = await Future.wait<dynamic>([
      dio
          .get<Map<String, dynamic>>('/dashboard-summary')
          .then<dynamic>((r) => r)
          .catchError((Object e) => e),
      dio
          .get<Map<String, dynamic>>('/cloud')
          .then<dynamic>((r) => r)
          .catchError((Object e) => e),
    ]);

    if (!mounted) return;

    final summaryRes = results[0];
    final cloudRes = results[1];
    bool anyOk = false;

    if (summaryRes is! Exception && summaryRes is! Error) {
      anyOk = true;
      final data = summaryRes.data as Map<String, dynamic>? ?? const {};
      final rawUser = data['user'];
      if (rawUser is Map<String, dynamic>) {
        await ref
            .read(authControllerProvider.notifier)
            .updateCachedUser(UserModel.fromJson(rawUser));
      }
      final stats = data['stats'] as Map<String, dynamic>? ?? const {};
      _totalTasks = (stats['total_tasks'] as num?)?.toInt() ?? 0;
      _totalFiles = (stats['total_files'] as num?)?.toInt() ?? 0;
      _activeRooms = (stats['active_rooms'] as num?)?.toInt() ?? 0;

      final rawNotifs = data['notifications'];
      if (rawNotifs is List) {
        ref.read(notificationsProvider.notifier).setSystemNotifications(
              rawNotifs
                  .whereType<Map<String, dynamic>>()
                  .map(AppNotificationItem.fromSystemJson)
                  .toList(growable: false),
            );
      }
    } else {
      _summaryError = ApiException.messageOf(
        summaryRes,
        fallback: t.isEn
            ? 'Failed to load summary.'
            : 'Gagal memuat ringkasan.',
      );
    }

    if (cloudRes is! Exception && cloudRes is! Error) {
      anyOk = true;
      final data = cloudRes.data as Map<String, dynamic>? ?? const {};
      final list = data['data'];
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
        fallback: t.isEn
            ? 'Failed to load files.'
            : 'Gagal memuat berkas.',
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
    final isEn = t.isEn;
    final user = ref.watch(authControllerProvider).user;
    final displayName = (user?.displayName.isNotEmpty == true)
        ? user!.displayName
        : t.dashboardDefaultName;

    Widget buildTasksPanel({required bool stretch}) => _DashboardPanel(
          stretch: stretch,
          headerColor: AppColors.blue600,
          headerFg: AppColors.surface,
          icon: RemixIcons.calendarTodoLine,
          title: t.dashboardTasksTitle,
          statValue: _loading ? '...' : '$_totalTasks',
          statUnit: isEn ? 'tasks' : 'tugas',
          footerLabel: isEn ? 'Manage Schedule' : 'Atur Jadwal',
          onFooterTap: () => context.go(AppRoutes.calendar),
          body: _loading
              ? const Center(child: LoadingSpinner(text: ''))
              : _summaryError.isNotEmpty && _totalTasks == 0
                  ? _PanelErrorBody(message: _summaryError, onRetry: _load)
                  : _totalTasks == 0
                      ? _EmptyPanelBody(
                          expression: NotiExpression.tidur,
                          text: isEn
                              ? 'No tasks yet. You\'re all caught up!'
                              : 'Belum ada tugas. Aman, kamu lagi santai!',
                        )
                      : _SummaryPlaceholderRow(
                          icon: RemixIcons.calendarEventLine,
                          iconBg: AppColors.blue100,
                          iconColor: AppColors.blue600,
                          title: isEn
                              ? '$_totalTasks active task(s) recorded'
                              : '$_totalTasks tugas tercatat di jadwalmu',
                          subtitle: isEn
                              ? 'Detailed task view is coming soon on mobile.'
                              : 'Detail daftar tugas segera hadir di versi mobile.',
                        ),
        );

    Widget buildCloudPanel({required bool stretch}) => _DashboardPanel(
          stretch: stretch,
          headerColor: AppColors.sun400,
          headerFg: AppColors.navy900,
          icon: RemixIcons.cloudLine,
          title: t.dashboardFilesTitle,
          statValue: _loading ? '...' : '$_totalFiles',
          statUnit: isEn ? 'files' : 'berkas',
          footerLabel: isEn ? 'Open Cloud' : 'Buka Cloud',
          onFooterTap: () => context.go(AppRoutes.cloud),
          body: _loading
              ? const Center(child: LoadingSpinner(text: ''))
              : _cloudError.isNotEmpty && _recentFiles.isEmpty
                  ? _PanelErrorBody(message: _cloudError, onRetry: _load)
                  : _recentFiles.isEmpty
                      ? _EmptyPanelBody(
                          expression: NotiExpression.bingung,
                          text: isEn
                              ? 'Your Cloud is empty. Start by uploading some notes!'
                              : 'Cloud-mu masih kosong. Yuk isi pakai catatan kuliah!',
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < _recentFiles.length; i++) ...[
                              _DashboardFileRow(file: _recentFiles[i]),
                              if (i < _recentFiles.length - 1)
                                const SizedBox(height: 14),
                            ],
                          ],
                        ),
        );

    Widget buildRoomsPanel({required bool stretch}) => _DashboardPanel(
          stretch: stretch,
          headerColor: AppColors.mint500,
          headerFg: AppColors.surface,
          icon: RemixIcons.groupLine,
          title: t.dashboardRoomsTitle,
          statValue: _loading ? '...' : '$_activeRooms',
          statUnit: isEn ? 'active rooms' : 'room aktif',
          footerLabel: isEn ? 'Find Rooms' : 'Cari Teman',
          onFooterTap: () => context.go(AppRoutes.collaboration),
          body: _loading
              ? const Center(child: LoadingSpinner(text: ''))
              : _summaryError.isNotEmpty && _activeRooms == 0
                  ? _PanelErrorBody(message: _summaryError, onRetry: _load)
                  : _activeRooms == 0
                      ? _EmptyPanelBody(
                          expression: NotiExpression.semangat,
                          text: isEn
                              ? 'No active rooms. Invite your friends to collaborate!'
                              : 'Belum ada room diskusi. Ajak temanmu gabung yuk!',
                        )
                      : _SummaryPlaceholderRow(
                          icon: RemixIcons.teamLine,
                          iconBg: AppColors.mintSoft,
                          iconColor: AppColors.mintDark,
                          title: isEn
                              ? '$_activeRooms study room(s) currently active'
                              : '$_activeRooms room diskusi sedang aktif',
                          subtitle: isEn
                              ? 'Room chat screen is coming soon on mobile.'
                              : 'Halaman ruang diskusi segera hadir di versi mobile.',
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
                  // Welcome Hero Banner matching dashboard.png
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
                                color: AppColors.surface.withValues(alpha: 0.45),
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.dashboardGreeting(displayName),
                                        style: AppTextStyles.displayMd.copyWith(
                                          fontSize: isWide ? 36 : 26,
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
                                  size: isWide ? 116 : 86,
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
                        color: const Color(0xFFFFF0EE),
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

class _DashboardPanel extends StatelessWidget {
  const _DashboardPanel({
    required this.headerColor,
    required this.headerFg,
    required this.icon,
    required this.title,
    required this.statValue,
    required this.statUnit,
    required this.body,
    required this.footerLabel,
    required this.onFooterTap,
    this.stretch = false,
  });

  final Color headerColor;
  final Color headerFg;
  final IconData icon;
  final String title;
  final String statValue;
  final String statUnit;
  final Widget body;
  final String footerLabel;
  final VoidCallback onFooterTap;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final bodyContainer = Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(20),
      child: body,
    );

    return AppCard(
      padding: AppCardPadding.none,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md - 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: stretch ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: headerColor,
                border: const Border(
                  bottom: BorderSide(color: AppColors.navy900, width: 2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 22, color: headerFg),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.cardTitle.copyWith(
                            color: headerFg,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        statValue,
                        style: AppTextStyles.displayMd.copyWith(
                          color: headerFg,
                          fontSize: 32,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        statUnit,
                        style: AppTextStyles.label.copyWith(
                          color: headerFg.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (stretch) Expanded(child: bodyContainer) else bodyContainer,
            InkWell(
              onTap: onFooterTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: const BoxDecoration(
                  color: AppColors.bg,
                  border: Border(
                    top: BorderSide(color: AppColors.line, width: 2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      footerLabel,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.blue600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      RemixIcons.arrowRightLine,
                      size: 16,
                      color: AppColors.blue600,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelErrorBody extends StatelessWidget {
  const _PanelErrorBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          const Icon(
            RemixIcons.errorWarningLine,
            size: 28,
            color: AppColors.coral500,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.small.copyWith(color: AppColors.coralNotifInk),
          ),
          const SizedBox(height: 10),
          AppButton(
            size: AppButtonSize.sm,
            variant: AppButtonVariant.secondary,
            onPressed: onRetry,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}

class _DashboardFileRow extends StatelessWidget {
  const _DashboardFileRow({required this.file});

  final Map<String, dynamic> file;

  @override
  Widget build(BuildContext context) {
    final title = file['title']?.toString() ?? 'File';
    final rawType = file['type']?.toString().trim().toUpperCase() ?? '';
    final ext = rawType.isNotEmpty && rawType != 'FILES' && rawType != 'ALL'
        ? rawType
        : (title.contains('.')
            ? title.split('.').last.trim().toUpperCase()
            : 'FILE');
    final sizeLabel = file['size_label']?.toString() ?? '';

    final (Color bg, Color fg) = switch (ext) {
      'PDF' => (const Color(0xFFFEE2E2), const Color(0xFFDC2626)),
      'DOC' || 'DOCX' => (const Color(0xFFDBEAFE), const Color(0xFF2563EB)),
      'JPG' || 'JPEG' || 'PNG' || 'WEBP' || 'SVG' => (
          const Color(0xFFFEF3C7),
          const Color(0xFFD97706),
        ),
      'XLS' || 'XLSX' || 'CSV' => (
          const Color(0xFFD1FAE5),
          const Color(0xFF059669),
        ),
      _ => (AppColors.bg, AppColors.muted),
    };

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(RemixIcons.fileLine, size: 20, color: fg),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      ext,
                      style: AppTextStyles.caption.copyWith(
                        color: fg,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (sizeLabel.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(sizeLabel, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryPlaceholderRow extends StatelessWidget {
  const _SummaryPlaceholderRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.label.copyWith(fontSize: 14.5)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTextStyles.caption),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyPanelBody extends StatelessWidget {
  const _EmptyPanelBody({required this.expression, required this.text});

  final NotiExpression expression;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Opacity(
            opacity: 0.6,
            child: NotiMascot(
              size: 80,
              expression: expression,
              decorative: true,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.small.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
