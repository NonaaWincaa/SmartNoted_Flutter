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
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../../shared/widgets/toast.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/cloud_repository.dart';
import '../domain/cloud_file_model.dart';
import 'widgets/cloud_dialogs.dart';
import 'widgets/cloud_file_card.dart';
import 'widgets/cloud_header_and_toolbar.dart';

/// Pixel-faithful mobile & responsive port of `frontend/src/cloud/Cloud.jsx`
/// matching `cloud.png`.
///
/// - Uses [CloudRepository] for `GET/POST/PUT/DELETE /cloud` and local pins.
/// - PDF thumbnails use clean document icons (no `pdfjs-dist`).
/// - Intentionally omits `DELETE /cloud/reset`.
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
    if (_uploading) return;
    final t = AppStrings.of(ref.read(languageProvider));

    try {
      final files = await FilePicker.pickFiles(type: FileType.any);
      if (files.isEmpty) return;

      final picked = files.first;
      final bytes = await picked.readAsBytes();
      if (bytes.length > ApiConstants.maxUploadSizeBytes) {
        ref
            .read(toastProvider.notifier)
            .error(t.cloudMaxSizeError(ApiConstants.maxUploadSizeMb));
        return;
      }

      setState(() {
        _uploading = true;
        _error = '';
      });

      final model = await ref
          .read(cloudRepositoryProvider)
          .uploadFile(bytes: bytes, filename: picked.name);
      if (mounted && model != null) {
        setState(() => _files = [model, ..._files]);
        ref
            .read(toastProvider.notifier)
            .success(t.cloudUploadSuccess(picked.name));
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
    final t = AppStrings.of(ref.read(languageProvider));
    final key = file.id.toString();
    final exists = _pinnedIds.contains(key);
    final next = exists
        ? _pinnedIds.where((id) => id != key).toList()
        : [key, ..._pinnedIds];

    setState(() => _pinnedIds = next);
    await ref.read(cloudRepositoryProvider).writePinnedIds(_userId(), next);
    ref.read(toastProvider.notifier).success(
          exists ? t.cloudUnpinnedMsg(file.title) : t.cloudPinnedMsg(file.title),
        );
  }

  Future<void> _renameFile(CloudFileModel file) async {
    final t = AppStrings.of(ref.read(languageProvider));
    final nextTitle = await showCloudRenameDialog(
      context,
      t: t,
      currentTitle: file.title,
    );
    if (nextTitle == null || nextTitle.isEmpty || nextTitle == file.title) {
      return;
    }

    try {
      final model = await ref
          .read(cloudRepositoryProvider)
          .renameFile(id: file.id, title: nextTitle);
      if (mounted && model != null) {
        setState(() {
          _files = _files.map((f) => f.id == file.id ? model : f).toList();
        });
        ref.read(toastProvider.notifier).success(t.cloudRenameSuccess);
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
      icon: RemixIcons.deleteBin6Line,
      tone: ConfirmDialogTone.danger,
    );
    if (!confirmed || !mounted) return;

    try {
      final repo = ref.read(cloudRepositoryProvider);
      await repo.deleteFile(file.id);
      final nextPins =
          _pinnedIds.where((id) => id != file.id.toString()).toList();
      await repo.writePinnedIds(_userId(), nextPins);
      if (mounted) {
        setState(() {
          _files = _files.where((f) => f.id != file.id).toList();
          _pinnedIds = nextPins;
        });
        ref.read(toastProvider.notifier).success(t.cloudDeleteSuccess);
      }
    } catch (e) {
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .error(ApiException.messageOf(e, fallback: t.cloudDeleteFailed));
      }
    }
  }

  Future<void> _downloadFile(CloudFileModel file) async {
    final t = AppStrings.of(ref.read(languageProvider));
    final url = file.resolvedUrl;
    if (url.isEmpty) {
      ref.read(toastProvider.notifier).error(t.cloudUrlUnavailable);
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ref.read(toastProvider.notifier).error(t.cloudOpenLinkFailed);
    }
  }

  void _openPreview(CloudFileModel file) {
    final t = AppStrings.of(ref.read(languageProvider));
    showCloudPreviewDialog(
      context,
      t: t,
      file: file,
      onDownload: () => _downloadFile(file),
    );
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
            constraints: const BoxConstraints(maxWidth: 1180),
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
                    EmptyState(
                      title: hasFilter
                          ? t.cloudSearchEmptyTitle
                          : t.cloudEmptyTitle,
                      description:
                          hasFilter ? t.cloudSearchEmptyDesc : t.cloudEmptyDesc,
                      visual: NotiMascot(
                        expression: query.isNotEmpty
                            ? NotiExpression.bingung
                            : NotiExpression.tidur,
                        size: 72,
                        decorative: true,
                      ),
                      actionLabel: hasFilter ? t.cloudResetFilter : null,
                      onAction: hasFilter
                          ? () {
                              _searchCtrl.clear();
                              setState(() {
                                _search = '';
                                _filterType = 'ALL';
                              });
                            }
                          : null,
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
