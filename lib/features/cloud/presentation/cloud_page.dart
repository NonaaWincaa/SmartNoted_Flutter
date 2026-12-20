import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/prefs_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_badge.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../../shared/widgets/toast.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/cloud_file_model.dart';

/// Pixel-faithful mobile & responsive port of `frontend/src/cloud/Cloud.jsx`
/// matching `cloud.png`.
///
/// - Uses `GET /cloud`, `POST /cloud`, `PUT /cloud/{id}`, `DELETE /cloud/{id}`.
/// - Local pins persisted per user via `shared_preferences` (`useCloudPins.js`).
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

  String _pinsKey() {
    final userId = ref.read(authControllerProvider).user?.id;
    return ApiConstants.cloudPinsKey(userId);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    final storedPins = ref.read(prefsStorageProvider).getStringList(_pinsKey());
    try {
      final res =
          await ref.read(dioProvider).get<Map<String, dynamic>>('/cloud');
      final rawList = res.data?['data'] as List<dynamic>? ?? const [];
      final files = rawList
          .whereType<Map<String, dynamic>>()
          .map(CloudFileModel.fromJson)
          .toList(growable: false);

      final storage = res.data?['storage'] as Map<String, dynamic>?;
      final quota = (storage?['quota_bytes'] as num?)?.toInt();

      final validIds = files.map((f) => f.id.toString()).toSet();
      final prunedPins = storedPins.where(validIds.contains).toList();
      if (prunedPins.length != storedPins.length) {
        await ref
            .read(prefsStorageProvider)
            .setStringList(_pinsKey(), prunedPins);
      }

      if (!mounted) return;
      setState(() {
        _files = files;
        _pinnedIds = prunedPins;
        if (quota != null && quota > 0) _quotaBytes = quota;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final isEn = ref.read(languageProvider) == AppLanguage.en;
      setState(() {
        _pinnedIds = storedPins;
        _error = ApiException.messageOf(
          e,
          fallback: isEn
              ? 'Failed to load Cloud files.'
              : 'Gagal memuat daftar file Cloud.',
        );
        _loading = false;
      });
    }
  }

  Future<void> _pickAndUpload() async {
    if (_uploading) return;
    final isEn = ref.read(languageProvider) == AppLanguage.en;

    try {
      final files = await FilePicker.pickFiles(type: FileType.any);
      if (files.isEmpty) return;

      final picked = files.first;
      final bytes = await picked.readAsBytes();
      if (bytes.length > ApiConstants.maxUploadSizeBytes) {
        ref.read(toastProvider.notifier).error(
              isEn
                  ? 'Maximum file size is ${ApiConstants.maxUploadSizeMb} MB.'
                  : 'Ukuran file maksimal ${ApiConstants.maxUploadSizeMb} MB.',
            );
        return;
      }

      final multipart = MultipartFile.fromBytes(
        bytes,
        filename: picked.name,
      );

      setState(() {
        _uploading = true;
        _error = '';
      });

      final formData = FormData.fromMap({
        'title': picked.name,
        'file': multipart,
      });

      final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
            '/cloud',
            data: formData,
            options: Options(contentType: 'multipart/form-data'),
          );

      final created = res.data?['data'];
      if (mounted && created is Map<String, dynamic>) {
        final model = CloudFileModel.fromJson(created);
        setState(() => _files = [model, ..._files]);
        ref.read(toastProvider.notifier).success(
              isEn
                  ? '"${picked.name}" uploaded successfully!'
                  : '"${picked.name}" berhasil diunggah!',
            );
      }
    } catch (e) {
      if (mounted) {
        final msg = ApiException.messageOf(
          e,
          fallback: isEn ? 'Upload failed.' : 'Gagal mengunggah file.',
        );
        ref.read(toastProvider.notifier).error(msg);
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _togglePin(CloudFileModel file) async {
    final isEn = ref.read(languageProvider) == AppLanguage.en;
    final key = file.id.toString();
    final exists = _pinnedIds.contains(key);
    final next = exists
        ? _pinnedIds.where((id) => id != key).toList()
        : [key, ..._pinnedIds];

    setState(() => _pinnedIds = next);
    await ref.read(prefsStorageProvider).setStringList(_pinsKey(), next);
    ref.read(toastProvider.notifier).success(
          exists
              ? (isEn
                  ? 'Unpinned "${file.title}"'
                  : '"${file.title}" dilepas dari sematan')
              : (isEn ? 'Pinned "${file.title}"' : '"${file.title}" disematkan'),
        );
  }

  Future<void> _renameFile(CloudFileModel file) async {
    final isEn = ref.read(languageProvider) == AppLanguage.en;
    final ctrl = TextEditingController(text: file.title);
    final nextTitle = await showDialog<String>(
      context: context,
      barrierColor: AppColors.modalBackdrop,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: const BorderSide(color: AppColors.navy900, width: 2),
        ),
        title: Text(
          isEn ? 'Rename File' : 'Ubah Nama File',
          style: AppTextStyles.cardTitle.copyWith(fontSize: 19),
        ),
        content: AppTextField(
          controller: ctrl,
          label: isEn ? 'File name' : 'Nama file',
          hintText: isEn ? 'Enter new file name' : 'Masukkan nama file baru',
          prefixIcon: RemixIcons.pencilLine,
        ),
        actions: [
          AppButton(
            size: AppButtonSize.sm,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(isEn ? 'Cancel' : 'Batal'),
          ),
          AppButton(
            size: AppButtonSize.sm,
            onPressed: () => Navigator.of(dialogCtx).pop(ctrl.text.trim()),
            child: Text(isEn ? 'Save' : 'Simpan'),
          ),
        ],
      ),
    );
    ctrl.dispose();

    if (nextTitle == null || nextTitle.isEmpty || nextTitle == file.title) {
      return;
    }

    try {
      final res = await ref.read(dioProvider).put<Map<String, dynamic>>(
            '/cloud/${file.id}',
            data: {'title': nextTitle},
          );
      final updated = res.data?['data'];
      if (mounted && updated is Map<String, dynamic>) {
        final model = CloudFileModel.fromJson(updated);
        setState(() {
          _files = _files.map((f) => f.id == file.id ? model : f).toList();
        });
        ref.read(toastProvider.notifier).success(
              isEn ? 'File renamed.' : 'Nama file berhasil diperbarui.',
            );
      }
    } catch (e) {
      if (mounted) {
        ref.read(toastProvider.notifier).error(
              ApiException.messageOf(
                e,
                fallback: isEn
                    ? 'Failed to rename file.'
                    : 'Gagal memperbarui nama file.',
              ),
            );
      }
    }
  }

  Future<void> _deleteFile(CloudFileModel file) async {
    final isEn = ref.read(languageProvider) == AppLanguage.en;
    final confirmed = await ConfirmDialog.show(
      context,
      title: isEn ? 'Delete File' : 'Hapus File',
      message: isEn
          ? 'Are you sure you want to delete "${file.title}"? This action cannot be undone.'
          : 'Yakin ingin menghapus "${file.title}"? File yang dihapus tidak dapat dikembalikan.',
      confirmLabel: isEn ? 'Delete' : 'Hapus',
      icon: RemixIcons.deleteBin6Line,
      tone: ConfirmDialogTone.danger,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(dioProvider).delete<dynamic>('/cloud/${file.id}');
      final nextPins =
          _pinnedIds.where((id) => id != file.id.toString()).toList();
      await ref.read(prefsStorageProvider).setStringList(_pinsKey(), nextPins);
      if (mounted) {
        setState(() {
          _files = _files.where((f) => f.id != file.id).toList();
          _pinnedIds = nextPins;
        });
        ref.read(toastProvider.notifier).success(
              isEn ? 'File deleted.' : 'File berhasil dihapus.',
            );
      }
    } catch (e) {
      if (mounted) {
        ref.read(toastProvider.notifier).error(
              ApiException.messageOf(
                e,
                fallback:
                    isEn ? 'Failed to delete file.' : 'Gagal menghapus file.',
              ),
            );
      }
    }
  }

  Future<void> _downloadFile(CloudFileModel file) async {
    final isEn = ref.read(languageProvider) == AppLanguage.en;
    final url = file.resolvedUrl;
    if (url.isEmpty) {
      ref.read(toastProvider.notifier).error(
            isEn ? 'File URL is unavailable.' : 'Tautan file tidak tersedia.',
          );
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ref.read(toastProvider.notifier).error(
            isEn ? 'Could not open file link.' : 'Gagal membuka tautan file.',
          );
    }
  }

  void _openPreview(CloudFileModel file) {
    final isEn = ref.read(languageProvider) == AppLanguage.en;
    showDialog<void>(
      context: context,
      barrierColor: AppColors.modalBackdrop,
      builder: (dialogCtx) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: const BorderSide(color: AppColors.navy900, width: 2),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppBadge(
                      label: file.badgeLabel,
                      backgroundColor: _toneBg(file),
                      textColor: _toneFg(file),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        file.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        RemixIcons.closeLine,
                        color: AppColors.navy900,
                      ),
                      onPressed: () => Navigator.of(dialogCtx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: _toneBg(file),
                    borderRadius: AppRadius.mdAll,
                    border: Border.all(color: AppColors.lineStrong, width: 2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: file.isImage && file.resolvedUrl.isNotEmpty
                      ? Image.network(
                          file.resolvedUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => _FileThumbIcon(file: file),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _FileThumbIcon(file: file, size: 52),
                            const SizedBox(height: 10),
                            Text(
                              isEn
                                  ? 'Tap Download to view this file'
                                  : 'Tekan Unduh untuk membuka file ini',
                              style: AppTextStyles.small,
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 14),
                Text(
                  '${CloudFileModel.formatBytes(file.sizeBytes, isEn: isEn)}'
                  '${file.createdAt != null ? ' · ${CloudFileModel.formatRelativeTime(file.createdAt, isEn: isEn)}' : ''}',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        icon: RemixIcons.download2Line,
                        size: AppButtonSize.sm,
                        onPressed: () {
                          Navigator.of(dialogCtx).pop();
                          _downloadFile(file);
                        },
                        child: Text(isEn ? 'Download' : 'Unduh'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = ref.watch(languageProvider) == AppLanguage.en;
    final usedBytes = _files.fold<int>(0, (sum, f) => sum + f.sizeBytes);
    final usedPct = _quotaBytes > 0
        ? (usedBytes / _quotaBytes).clamp(0.0, 1.0)
        : 0.0;
    final pctInt = (usedPct * 100).round();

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

    final filters = <(String key, String label)>[
      ('ALL', isEn ? 'All Files' : 'Semua File'),
      ('IMAGE', isEn ? 'Images' : 'Gambar'),
      ('DOCUMENT', isEn ? 'Documents' : 'Dokumen'),
      ('MEDIA', 'Audio/Video'),
    ];

    final quotaHint = pctInt > 90
        ? (isEn
            ? 'Almost full! Remove unused files.'
            : 'Hampir penuh! Hapus file yang sudah tidak dipakai.')
        : pctInt > 80
            ? (isEn
                ? 'Storage is getting warm.'
                : 'Penyimpanan mulai terisi cukup banyak.')
            : (isEn
                ? 'Plenty of room for new study materials!'
                : 'Masih banyak ruang buat materi baru!');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 880;
        final hPad = isWide ? 24.0 : AppSpacing.pagePadding;

        final quotaCard = AppCard(
          padding: AppCardPadding.md,
          borderColor: AppColors.lineStrong,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      isEn ? 'Storage Used' : 'Kapasitas Terpakai',
                      style: AppTextStyles.small.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${CloudFileModel.formatBytes(usedBytes, isEn: isEn)} / ${CloudFileModel.formatBytes(_quotaBytes, isEn: isEn)}',
                      textAlign: TextAlign.end,
                      style: AppTextStyles.label.copyWith(fontSize: 13.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: AppRadius.pillAll,
                child: Container(
                  height: 10,
                  color: AppColors.blue100,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: usedPct < 0.01 && usedBytes > 0
                          ? 0.015
                          : usedPct,
                      child: Container(
                        decoration: BoxDecoration(
                          color: pctInt > 90
                              ? AppColors.coral500
                              : AppColors.blue600,
                          borderRadius: AppRadius.pillAll,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(quotaHint, style: AppTextStyles.caption),
            ],
          ),
        );

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, isWide ? 28 : 20, hPad, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card matching cloud.png
                  Container(
                    padding: EdgeInsets.all(isWide ? 26 : 18),
                    decoration: BoxDecoration(
                      color: AppColors.sunSoft,
                      borderRadius: AppRadius.lgAll,
                      border: Border.all(color: AppColors.sun400, width: 2),
                      boxShadow: AppShadows.card3d,
                    ),
                    child: isWide
                        ? Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: _buildHeaderText(isEn),
                              ),
                              const SizedBox(width: 24),
                              Expanded(flex: 4, child: quotaCard),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeaderText(isEn),
                              const SizedBox(height: 16),
                              quotaCard,
                            ],
                          ),
                  ),
                  const SizedBox(height: 18),

                  // Upload Card
                  InkWell(
                    borderRadius: AppRadius.mdAll,
                    onTap: _uploading ? null : _pickAndUpload,
                    child: AppCard(
                      padding: AppCardPadding.md,
                      borderColor: AppColors.lineStrong,
                      child: isWide
                          ? Row(
                              children: [
                                _UploadIcon(uploading: _uploading),
                                const SizedBox(width: 14),
                                Expanded(child: _UploadText(isEn: isEn, uploading: _uploading)),
                                const SizedBox(width: 12),
                                AppButton(
                                  variant: AppButtonVariant.accent,
                                  size: AppButtonSize.sm,
                                  loading: _uploading,
                                  icon: RemixIcons.addLine,
                                  onPressed: _uploading ? null : _pickAndUpload,
                                  child: Text(
                                    _uploading
                                        ? (isEn ? 'Uploading...' : 'Mengunggah...')
                                        : (isEn ? 'Choose File' : 'Pilih File'),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    _UploadIcon(uploading: _uploading),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _UploadText(
                                        isEn: isEn,
                                        uploading: _uploading,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                AppButton(
                                  variant: AppButtonVariant.accent,
                                  size: AppButtonSize.sm,
                                  fullWidth: true,
                                  loading: _uploading,
                                  icon: RemixIcons.addLine,
                                  onPressed: _uploading ? null : _pickAndUpload,
                                  child: Text(
                                    _uploading
                                        ? (isEn ? 'Uploading...' : 'Mengunggah...')
                                        : (isEn ? 'Choose File' : 'Pilih File'),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Search & Filters toolbar
                  AppCard(
                    padding: AppCardPadding.md,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isWide)
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _searchCtrl,
                                  hintText: isEn
                                      ? 'Search file name...'
                                      : 'Cari nama file...',
                                  prefixIcon: RemixIcons.searchLine,
                                ),
                              ),
                              if (!_loading) ...[
                                const SizedBox(width: 16),
                                Text(
                                  isEn
                                      ? '${filtered.length} files · ${CloudFileModel.formatBytes(filteredBytes, isEn: true)}'
                                      : '${filtered.length} file disimpan · ${CloudFileModel.formatBytes(filteredBytes)}',
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          )
                        else ...[
                          AppTextField(
                            controller: _searchCtrl,
                            hintText: isEn
                                ? 'Search file name...'
                                : 'Cari nama file...',
                            prefixIcon: RemixIcons.searchLine,
                          ),
                          if (!_loading) ...[
                            const SizedBox(height: 8),
                            Text(
                              isEn
                                  ? '${filtered.length} files · ${CloudFileModel.formatBytes(filteredBytes, isEn: true)}'
                                  : '${filtered.length} file disimpan · ${CloudFileModel.formatBytes(filteredBytes)}',
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final f in filters) ...[
                                _FilterPill(
                                  label: f.$2,
                                  active: _filterType == f.$1,
                                  onTap: () => setState(() => _filterType = f.$1),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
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
                            child: Text(isEn ? 'Retry' : 'Coba lagi'),
                          ),
                        ],
                      ),
                    )
                  else if (filtered.isEmpty)
                    EmptyState(
                      title: query.isNotEmpty || _filterType != 'ALL'
                          ? (isEn
                              ? 'Hmm, no files found'
                              : 'Yah, file-nya gak ketemu')
                          : (isEn
                              ? 'Your Cloud is quiet right now'
                              : 'Cloud-mu masih sepi nih'),
                      description: query.isNotEmpty || _filterType != 'ALL'
                          ? (isEn
                              ? 'Try a different search keyword or switch the file type filter.'
                              : 'Coba ganti kata kunci pencarian atau pilih filter tipe file lainnya ya.')
                          : (isEn
                              ? 'Upload your first lecture note, PDF, or whiteboard photo to keep it safe here.'
                              : 'Unggah catatan kuliah, PDF, atau foto papan tulis pertamamu biar tersimpan rapi di sini.'),
                      visual: NotiMascot(
                        expression: query.isNotEmpty
                            ? NotiExpression.bingung
                            : NotiExpression.tidur,
                        size: 72,
                        decorative: true,
                      ),
                      actionLabel: query.isNotEmpty || _filterType != 'ALL'
                          ? (isEn ? 'Reset Filter' : 'Reset Filter')
                          : null,
                      onAction: query.isNotEmpty || _filterType != 'ALL'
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
                      _SectionHeading(
                        icon: RemixIcons.pushpinFill,
                        iconColor: AppColors.blue600,
                        label: isEn ? 'Pinned' : 'Disematkan',
                        count: pinned.length,
                      ),
                      const SizedBox(height: 12),
                      _FileGrid(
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
                      _SectionHeading(
                        icon: RemixIcons.folder3Line,
                        iconColor: AppColors.blue600,
                        label: isEn ? 'All Files' : 'Semua File',
                        count: regular.length,
                      ),
                      const SizedBox(height: 12),
                      _FileGrid(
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

  Widget _buildHeaderText(bool isEn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBadge(
          label: isEn ? 'Storage Space' : 'Ruang Penyimpanan',
          icon: RemixIcons.cloudLine,
          backgroundColor: AppColors.surface,
          textColor: AppColors.navy900,
          borderColor: AppColors.sun400,
        ),
        const SizedBox(height: 10),
        Text(
          'Cloud',
          style: AppTextStyles.displayMd.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 4),
        Text(
          isEn
              ? 'Save modules, note photos, and all your study materials here.'
              : 'Simpan modul, foto catatan, dan semua materi kuliahmu di sini.',
          style: AppTextStyles.bodyMuted,
        ),
      ],
    );
  }
}

class _UploadIcon extends StatelessWidget {
  const _UploadIcon({required this.uploading});
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.blue100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blue500, width: 1.5),
      ),
      child: Icon(
        uploading ? RemixIcons.loader4Line : RemixIcons.uploadCloud2Line,
        size: 24,
        color: AppColors.blue600,
      ),
    );
  }
}

class _UploadText extends StatelessWidget {
  const _UploadText({required this.isEn, required this.uploading});
  final bool isEn;
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          uploading
              ? (isEn ? 'Uploading file...' : 'Mengunggah file...')
              : (isEn
                  ? 'Tap to Upload a File'
                  : 'Klik atau Pilih File di Sini'),
          style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 2),
        Text(
          isEn
              ? 'Maximum file size ${ApiConstants.maxUploadSizeMb} MB per upload.'
              : 'Maksimal ukuran file ${ApiConstants.maxUploadSizeMb} MB per unggahan.',
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.pillAll,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.blue600 : AppColors.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(
            color: active ? AppColors.navy900 : AppColors.lineStrong,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            fontSize: 13.5,
            color: active ? AppColors.surface : AppColors.navy900,
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.cardTitle.copyWith(fontSize: 17)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.sun400,
            borderRadius: AppRadius.pillAll,
            border: Border.all(color: AppColors.navy900, width: 1.5),
          ),
          child: Text(
            '$count',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.navy900,
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _FileGrid extends StatelessWidget {
  const _FileGrid({
    required this.files,
    required this.pinned,
    required this.maxWidth,
    required this.onOpen,
    required this.onTogglePin,
    required this.onDownload,
    required this.onRename,
    required this.onDelete,
  });

  final List<CloudFileModel> files;
  final bool pinned;
  final double maxWidth;
  final ValueChanged<CloudFileModel> onOpen;
  final ValueChanged<CloudFileModel> onTogglePin;
  final ValueChanged<CloudFileModel> onDownload;
  final ValueChanged<CloudFileModel> onRename;
  final ValueChanged<CloudFileModel> onDelete;

  @override
  Widget build(BuildContext context) {
    final cols = maxWidth >= 960
        ? 4
        : maxWidth >= 680
            ? 3
            : maxWidth >= 340
                ? 2
                : 1;
    const gap = 14.0;
    final cardWidth = ((maxWidth - gap * (cols - 1)) / cols).clamp(140.0, 420.0);

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final file in files)
          SizedBox(
            width: cardWidth,
            child: _CloudFileCard(
              file: file,
              pinned: pinned,
              onOpen: () => onOpen(file),
              onTogglePin: () => onTogglePin(file),
              onDownload: () => onDownload(file),
              onRename: () => onRename(file),
              onDelete: () => onDelete(file),
            ),
          ),
      ],
    );
  }
}

class _CloudFileCard extends ConsumerWidget {
  const _CloudFileCard({
    required this.file,
    required this.pinned,
    required this.onOpen,
    required this.onTogglePin,
    required this.onDownload,
    required this.onRename,
    required this.onDelete,
  });

  final CloudFileModel file;
  final bool pinned;
  final VoidCallback onOpen;
  final VoidCallback onTogglePin;
  final VoidCallback onDownload;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn = ref.watch(languageProvider) == AppLanguage.en;
    final bg = _toneBg(file);
    final fg = _toneFg(file);
    final thumbUrl = file.resolvedThumbUrl;
    final uploaded = CloudFileModel.formatRelativeTime(
      file.createdAt,
      isEn: isEn,
    );
    final sizeText = file.sizeBytes > 0
        ? CloudFileModel.formatBytes(file.sizeBytes, isEn: isEn)
        : file.sizeLabel;

    return InkWell(
      borderRadius: AppRadius.mdAll,
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(
            color: pinned ? AppColors.sun400 : AppColors.line,
            width: 2,
          ),
          boxShadow: AppShadows.hardOffset(
            pinned ? AppColors.sun400.withValues(alpha: 0.45) : AppColors.lineStrong,
            3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thumbnail area
            Container(
              height: 112,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: AppRadius.smAll,
                border: Border.all(color: fg.withValues(alpha: 0.45), width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (thumbUrl.isNotEmpty)
                    Image.network(
                      thumbUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _FileThumbIcon(file: file),
                    )
                  else
                    _FileThumbIcon(file: file),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.94),
                        borderRadius: AppRadius.pillAll,
                        border: Border.all(color: fg, width: 1.2),
                      ),
                      child: Text(
                        file.badgeLabel,
                        style: AppTextStyles.caption.copyWith(
                          color: fg,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: onTogglePin,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: pinned ? AppColors.sun400 : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: pinned ? AppColors.navy900 : AppColors.lineStrong,
                            width: 1.5,
                          ),
                          boxShadow: pinned
                              ? const [
                                  BoxShadow(
                                    color: AppColors.navy900,
                                    offset: Offset(0, 2),
                                    blurRadius: 0,
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          pinned
                              ? RemixIcons.pushpinFill
                              : RemixIcons.pushpinLine,
                          size: 15,
                          color: pinned ? AppColors.navy900 : AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              file.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(
                fontSize: 13,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              uploaded.isNotEmpty ? '$sizeText · $uploaded' : sizeText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onDownload,
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: AppColors.blue100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.blue500, width: 1.5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            RemixIcons.download2Line,
                            size: 14,
                            color: AppColors.blue600,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              isEn ? 'Get' : 'Unduh',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.blue600,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                _MiniIconBtn(
                  icon: RemixIcons.pencilLine,
                  color: AppColors.muted,
                  onTap: onRename,
                ),
                const SizedBox(width: 5),
                _MiniIconBtn(
                  icon: RemixIcons.deleteBin6Line,
                  color: AppColors.dangerDark,
                  onTap: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  const _MiniIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.lineStrong, width: 1.5),
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}

Color _toneBg(CloudFileModel file) {
  if (file.isPdf) return const Color(0xFFFEE2E2);
  if (file.isSpreadsheet) return const Color(0xFFD1FAE5);
  if (file.isImage) return const Color(0xFFE8FBF3);
  if (file.isMedia) return const Color(0xFFFEF3C7);
  if (file.isDocument) return AppColors.blue100;
  return AppColors.systemSoft;
}

Color _toneFg(CloudFileModel file) {
  if (file.isPdf) return const Color(0xFFDC2626);
  if (file.isSpreadsheet) return const Color(0xFF059669);
  if (file.isImage) return AppColors.mintDark;
  if (file.isMedia) return AppColors.sunInk;
  if (file.isDocument) return AppColors.blue600;
  return AppColors.muted;
}

class _FileThumbIcon extends StatelessWidget {
  const _FileThumbIcon({required this.file, this.size = 34});

  final CloudFileModel file;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fg = _toneFg(file);
    final icon = file.isPdf
        ? RemixIcons.filePdf2Line
        : file.isSpreadsheet
            ? RemixIcons.fileExcel2Line
            : file.isImage
                ? RemixIcons.image2Line
                : file.isAudio
                    ? RemixIcons.music2Line
                    : file.isVideo
                        ? RemixIcons.filmLine
                        : file.isDocument
                            ? RemixIcons.fileTextLine
                            : RemixIcons.file3Line;

    return Center(
      child: Container(
        width: size + 22,
        height: size + 22,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: fg.withValues(alpha: 0.35), width: 1.5),
        ),
        child: Icon(icon, size: size, color: fg),
      ),
    );
  }
}
