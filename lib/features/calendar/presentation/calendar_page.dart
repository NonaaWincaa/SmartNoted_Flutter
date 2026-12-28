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
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../../shared/widgets/toast.dart';
import '../data/kalender_repository.dart';
import '../domain/kalender_task_model.dart';
import 'widgets/kalender_header_and_toolbar.dart';
import 'widgets/kalender_month_card.dart';
import 'widgets/kalender_task_card.dart';
import 'widgets/kalender_task_dialog.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  final _searchCtrl = TextEditingController();
  List<KalenderTaskModel> _tasks = const [];
  bool _loading = true;
  bool _mutating = false;
  String _error = '';
  String _search = '';
  String _priorityFilter = 'ALL';
  String? _selectedDateIso;
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      if (_search != _searchCtrl.text) {
        setState(() => _search = _searchCtrl.text);
      }
    });
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final tasks = await ref.read(kalenderRepositoryProvider).fetchTasks();
      if (!mounted) return;
      setState(() {
        _tasks = tasks;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final t = AppStrings.of(ref.read(languageProvider));
      setState(() {
        _error = ApiException.messageOf(
          e,
          fallback: t.isEn
              ? 'Failed to load calendar tasks.'
              : 'Gagal memuat daftar tugas kalender.',
        );
        _loading = false;
      });
    }
  }

  Future<void> _addTask() async {
    if (_mutating) return;
    final t = AppStrings.of(ref.read(languageProvider));
    final result = await KalenderTaskDialog.show(
      context,
      t: t,
      initialDateIso: _selectedDateIso,
    );
    if (result == null || !mounted) return;

    setState(() => _mutating = true);
    try {
      final created = await ref.read(kalenderRepositoryProvider).createTask(
            title: result.title,
            date: result.date,
            time: result.time,
            priority: result.priority,
            note: result.note,
          );
      if (!mounted) return;
      setState(() {
        _tasks = [created, ..._tasks];
        _mutating = false;
      });
      ref.read(toastProvider.notifier).success(
            t.isEn ? 'Task added!' : 'Tugas berhasil ditambahkan.',
          );
    } catch (e) {
      if (!mounted) return;
      setState(() => _mutating = false);
      ref.read(toastProvider.notifier).error(
            ApiException.messageOf(
              e,
              fallback:
                  t.isEn ? 'Failed to add task.' : 'Gagal menambahkan tugas.',
            ),
          );
    }
  }

  Future<void> _editTask(KalenderTaskModel task) async {
    if (_mutating) return;
    final t = AppStrings.of(ref.read(languageProvider));
    final result = await KalenderTaskDialog.show(
      context,
      t: t,
      initialTask: task,
    );
    if (result == null || !mounted) return;

    setState(() => _mutating = true);
    try {
      final updated = await ref.read(kalenderRepositoryProvider).updateTask(
            task.id,
            title: result.title,
            date: result.date,
            time: result.time,
            priority: result.priority,
            note: result.note,
          );
      if (!mounted) return;
      setState(() {
        _tasks = [
          for (final item in _tasks) item.id == task.id ? updated : item,
        ];
        _mutating = false;
      });
      ref.read(toastProvider.notifier).success(
            t.isEn ? 'Task updated!' : 'Tugas berhasil diperbarui.',
          );
    } catch (e) {
      if (!mounted) return;
      setState(() => _mutating = false);
      ref.read(toastProvider.notifier).error(
            ApiException.messageOf(
              e,
              fallback:
                  t.isEn ? 'Failed to update task.' : 'Gagal memperbarui tugas.',
            ),
          );
    }
  }

  Future<void> _deleteTask(KalenderTaskModel task) async {
    if (_mutating) return;
    final t = AppStrings.of(ref.read(languageProvider));
    final confirmed = await ConfirmDialog.show(
      context,
      title: t.isEn ? 'Delete Task?' : 'Hapus Tugas?',
      message: t.isEn
          ? 'Are you sure you want to delete "${task.title}"?'
          : 'Yakin ingin menghapus tugas "${task.title}"?',
      confirmLabel: t.isEn ? 'Delete' : 'Hapus',
    );
    if (!confirmed || !mounted) return;

    setState(() => _mutating = true);
    try {
      await ref.read(kalenderRepositoryProvider).deleteTask(task.id);
      if (!mounted) return;
      setState(() {
        _tasks = _tasks.where((item) => item.id != task.id).toList();
        _mutating = false;
      });
      ref.read(toastProvider.notifier).success(
            t.isEn ? 'Task deleted.' : 'Tugas berhasil dihapus.',
          );
    } catch (e) {
      if (!mounted) return;
      setState(() => _mutating = false);
      ref.read(toastProvider.notifier).error(
            ApiException.messageOf(
              e,
              fallback:
                  t.isEn ? 'Failed to delete task.' : 'Gagal menghapus tugas.',
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final isEn = t.isEn;
    final query = _search.trim().toLowerCase();

    final todayCount = _tasks.where((item) => item.isToday).length;
    final highCount = _tasks.where((item) => item.priority == 'high').length;

    final filtered = _tasks.where((item) {
      if (_priorityFilter != 'ALL' && item.priority != _priorityFilter) {
        return false;
      }
      if (_selectedDateIso != null) {
        final d = item.parsedDate;
        final iso = d != null ? KalenderTaskModel.formatIsoDate(d) : item.date;
        if (iso != _selectedDateIso) return false;
      }
      if (query.isNotEmpty) {
        final matchTitle = item.title.toLowerCase().contains(query);
        final matchNote = (item.note ?? '').toLowerCase().contains(query);
        if (!matchTitle && !matchNote) return false;
      }
      return true;
    }).toList(growable: false);

    final hasFilter =
        query.isNotEmpty || _priorityFilter != 'ALL' || _selectedDateIso != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final hPad = isWide ? 28.0 : AppSpacing.pagePadding;

        final taskListSection = _loading
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: LoadingSpinner()),
              )
            : _error.isNotEmpty
                ? AppCard(
                    padding: AppCardPadding.lg,
                    child: Column(
                      children: [
                        const NotiMascot(
                          expression: NotiExpression.bingung,
                          size: 80,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMuted,
                        ),
                        const SizedBox(height: 14),
                        AppButton(
                          size: AppButtonSize.sm,
                          variant: AppButtonVariant.secondary,
                          onPressed: _load,
                          child: Text(t.retry),
                        ),
                      ],
                    ),
                  )
                : filtered.isEmpty
                    ? AppCard(
                        padding: AppCardPadding.lg,
                        child: Column(
                          children: [
                            NotiMascot(
                              expression: hasFilter
                                  ? NotiExpression.bingung
                                  : NotiExpression.senang,
                              size: 88,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              hasFilter
                                  ? (isEn
                                      ? 'No matching tasks'
                                      : 'Tidak ada tugas yang cocok')
                                  : (isEn
                                      ? 'No tasks yet'
                                      : 'Belum ada tugas tercatat'),
                              style: AppTextStyles.cardTitle,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              hasFilter
                                  ? (isEn
                                      ? 'Try clearing your search or date filter.'
                                      : 'Coba reset pencarian atau filter tanggal.')
                                  : (isEn
                                      ? 'Click "Add Task" above to record your first deadline.'
                                      : 'Klik "Tambah Tugas" di atas untuk mencatat deadline pertamamu.'),
                              style: AppTextStyles.bodyMuted,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            if (hasFilter)
                              AppButton(
                                size: AppButtonSize.sm,
                                variant: AppButtonVariant.secondary,
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {
                                    _search = '';
                                    _priorityFilter = 'ALL';
                                    _selectedDateIso = null;
                                  });
                                },
                                child: Text(
                                    isEn ? 'Reset Filter' : 'Reset Filter'),
                              )
                            else
                              AppButton(
                                icon: RemixIcons.addLine,
                                size: AppButtonSize.sm,
                                onPressed: _addTask,
                                child: Text(
                                    isEn ? 'Add Task' : 'Tambah Tugas'),
                              ),
                          ],
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final task in filtered) ...[
                            KalenderTaskCard(
                              t: t,
                              task: task,
                              onEdit: () => _editTask(task),
                              onDelete: () => _deleteTask(task),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      );

        final monthCard = KalenderMonthCard(
          t: t,
          focusedMonth: _focusedMonth,
          selectedDateIso: _selectedDateIso,
          tasks: _tasks,
          onPrevMonth: () => setState(() {
            _focusedMonth = DateTime(
              _focusedMonth.year,
              _focusedMonth.month - 1,
            );
          }),
          onNextMonth: () => setState(() {
            _focusedMonth = DateTime(
              _focusedMonth.year,
              _focusedMonth.month + 1,
            );
          }),
          onToday: () => setState(() {
            final now = DateTime.now();
            _focusedMonth = DateTime(now.year, now.month);
            _selectedDateIso = KalenderTaskModel.formatIsoDate(now);
          }),
          onSelectDate: (iso) => setState(() => _selectedDateIso = iso),
        );

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, isWide ? 28 : 20, hPad, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KalenderHeaderBanner(
                    t: t,
                    isWide: isWide,
                    totalTasks: _tasks.length,
                    todayTasks: todayCount,
                    highPriorityTasks: highCount,
                  ),
                  const SizedBox(height: 18),
                  KalenderAddCard(
                    t: t,
                    isWide: isWide,
                    onAdd: _addTask,
                  ),
                  const SizedBox(height: 16),
                  KalenderToolbar(
                    t: t,
                    isWide: isWide,
                    searchController: _searchCtrl,
                    filteredCount: filtered.length,
                    activePriority: _priorityFilter,
                    selectedDateIso: _selectedDateIso,
                    onClearDateFilter: () =>
                        setState(() => _selectedDateIso = null),
                    onPriorityChanged: (next) =>
                        setState(() => _priorityFilter = next),
                  ),
                  const SizedBox(height: 20),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: monthCard),
                        const SizedBox(width: 20),
                        Expanded(flex: 7, child: taskListSection),
                      ],
                    )
                  else ...[
                    monthCard,
                    const SizedBox(height: 20),
                    taskListSection,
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
