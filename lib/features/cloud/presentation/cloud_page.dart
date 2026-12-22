import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/api_constants.dart';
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
import '../../auth/presentation/auth_controller.dart';
import '../data/cloud_repository.dart';
import '../domain/cloud_file_model.dart';
import 'widgets/cloud_dialogs.dart';
import 'widgets/cloud_header_and_toolbar.dart';
import 'widgets/cloud_list_widgets.dart';

class CloudPage extends ConsumerStatefulWidget {
  const CloudPage({super.key});

  @override
  ConsumerState<CloudPage> createState() => _CloudPageState();
}

class _CloudPageState extends ConsumerState<CloudPage> {
  final _searchCtrl = TextEditingController();
  List<CloudFileModel> _files = const [];
  List<String> _pinnedIds = const [];
  int _quotaBytes = 20 * 1024 * 1024 * 1024;
  bool _loading = true;
  bool _uploading = false;
  String _error = '';
  String _filterType = 'ALL';
  String _search = '';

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

  Object? _userId() => ref.read(authControllerProvider).user?.id;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    final repo = ref.read(cloudRepositoryProvider);
    final userId = _userId();
    final storedPins = repo.readPinnedIds(userId);
    try {
      final result = await repo.fetchFiles();
      final validIds = result.files.map((f) => f.id.toString()).toSet();
      final prunedPins = storedPins.where(validIds.contains).toList();
      if (prunedPins.length != storedPins.length) {
        await repo.writePinnedIds(userId, prunedPins);
      }

      if (!mounted) return;
      setState(() {
        _files = result.files;
        _pinnedIds = prunedPins;
        if (result.quotaBytes != null) _quotaBytes = result.quotaBytes!;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final t = AppStrings.of(ref.read(languageProvider));
      setState(() {
        _pinnedIds = storedPins;
        _error = ApiException.messageOf(e, fallback: t.cloudLoadFailed);
        _loading = false;
      });
    }
  }

  Future<void> _pickAndUpload() async {
    final t = AppStrings.of(ref.read(languageProvider));
    if (_uploading) return;

    try {
      final res = await FilePicker.pickFiles();
      if (res.isEmpty || !mounted) return;

      setState(() => _uploading = true);
      final file = res.first;
      final bytes = await file.readAsBytes();
      await ref
          .read(cloudRepositoryProvider)
          .uploadFile(bytes: bytes, filename: file.name);
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .success(t.cloudUploadSuccess(file.name));
        _load();
      }
    } catch (e) {
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .error(ApiException.messageOf(e, fallback: t.cloudUploadFailed));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _togglePin(CloudFileModel file) async {
    final userId = _userId();
    final idStr = file.id.toString();
    final repo = ref.read(cloudRepositoryProvider);
    final next = _pinnedIds.contains(idStr)
        ? _pinnedIds.where((id) => id != idStr).toList()
        : [..._pinnedIds, idStr];

    setState(() => _pinnedIds = next);
    await repo.writePinnedIds(userId, next);
  }

  void _openPreview(CloudFileModel file) {
    final url = Uri.parse('${ApiConstants.baseUrl}/cloud/${file.id}/view');
    launchUrl(url, mode: LaunchMode.externalApplication);
  }

  void _downloadFile(CloudFileModel file) {
    final url = Uri.parse('${ApiConstants.baseUrl}/cloud/${file.id}/download');
    launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _renameFile(CloudFileModel file) async {
    final t = AppStrings.of(ref.read(languageProvider));
    final next = await showCloudRenameDialog(
      context,
      t: t,
      currentTitle: file.title,
    );
    if (next == null || next == file.title || !mounted) return;

    try {
      await ref
          .read(cloudRepositoryProvider)
          .renameFile(id: file.id, title: next);
      if (mounted) {
        ref.read(toastProvider.notifier).success(t.cloudRenameSuccess);
        _load();
      }
    } catch (e) {
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .error(ApiException.messageOf(e, fallback: t.cloudRenameFailed));
      }
    }
  }

  Future<void> _deleteFile(CloudFileModel file) async {
    final t = AppStrings.of(ref.read(languageProvider));
    final confirmed = await ConfirmDialog.show(
      context,
      title: t.cloudDeleteTitle,
      message: t.cloudDeleteMessage(file.title),
      confirmLabel: t.cloudDeleteConfirm,
      tone: ConfirmDialogTone.danger,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(cloudRepositoryProvider).deleteFile(file.id);
      if (mounted) {
        ref.read(toastProvider.notifier).success(t.cloudDeleteSuccess);
        _load();
      }
    } catch (e) {
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .error(ApiException.messageOf(e, fallback: t.cloudDeleteFailed));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final usedBytes = _files.fold<int>(0, (sum, f) => sum + f.sizeBytes);
    final query = _search.trim().toLowerCase();
    final filtered = _files
        .where(
          (f) =>
              f.matchesFilter(_filterType) &&
              f.title.toLowerCase().contains(query),
        )
        .toList(growable: false);
    final pinned = filtered
        .where((f) => _pinnedIds.contains(f.id.toString()))
        .toList(growable: false);
    final regular = filtered
        .where((f) => !_pinnedIds.contains(f.id.toString()))
        .toList(growable: false);
    final filteredBytes = filtered.fold<int>(0, (sum, f) => sum + f.sizeBytes);
    final hasFilter = query.isNotEmpty || _filterType != 'ALL';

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
                  CloudHeaderBanner(
                    t: t,
                    isWide: isWide,
                    usedBytes: usedBytes,
                    quotaBytes: _quotaBytes,
                  ),
                  const SizedBox(height: 18),
                  CloudUploadCard(
                    t: t,
                    isWide: isWide,
                    uploading: _uploading,
                    onPick: _pickAndUpload,
                  ),
                  const SizedBox(height: 16),
                  CloudToolbar(
                    t: t,
                    isWide: isWide,
                    loading: _loading,
                    searchController: _searchCtrl,
                    filteredCount: filtered.length,
                    filteredBytes: filteredBytes,
                    activeFilter: _filterType,
                    onFilterChanged: (next) =>
                        setState(() => _filterType = next),
                  ),
                  const SizedBox(height: 22),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: LoadingSpinner()),
                    )
                  else if (_error.isNotEmpty)
                    AppCard(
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
                  else if (filtered.isEmpty)
                    CloudEmptyState(
                      t: t,
                      hasFilter: hasFilter,
                      query: query,
                      onReset: () {
                        _searchCtrl.clear();
                        setState(() {
                          _search = '';
                          _filterType = 'ALL';
                        });
                      },
                    )
                  else ...[
                    if (pinned.isNotEmpty) ...[
                      CloudSectionHeading(
                        icon: RemixIcons.pushpinFill,
                        iconColor: AppColors.blue600,
                        label: t.cloudSectionPinned,
                        count: pinned.length,
                      ),
                      const SizedBox(height: 12),
                      CloudFileGrid(
                        files: pinned,
                        pinned: true,
                        maxWidth: constraints.maxWidth - (hPad * 2),
                        onOpen: _openPreview,
                        onTogglePin: _togglePin,
                        onDownload: _downloadFile,
                        onRename: _renameFile,
                        onDelete: _deleteFile,
                      ),
                      const SizedBox(height: 24),
                    ],
                    if (regular.isNotEmpty) ...[
                      CloudSectionHeading(
                        icon: RemixIcons.folder3Line,
                        iconColor: AppColors.blue600,
                        label: t.cloudSectionAll,
                        count: regular.length,
                      ),
                      const SizedBox(height: 12),
                      CloudFileGrid(
                        files: regular,
                        pinned: false,
                        maxWidth: constraints.maxWidth - (hPad * 2),
                        onOpen: _openPreview,
                        onTogglePin: _togglePin,
                        onDownload: _downloadFile,
                        onRename: _renameFile,
                        onDelete: _deleteFile,
                      ),
                    ],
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
