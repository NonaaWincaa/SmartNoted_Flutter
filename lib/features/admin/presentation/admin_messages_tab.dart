import 'dart:async';

import 'package:dio/dio.dart';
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
import '../../../shared/widgets/noti_mascot.dart';
import '../../../shared/widgets/toast.dart';
import 'admin_shared.dart';

/// Port of `MessagesTab.jsx` matching `admin-pesan.png`.
/// Supports `GET /admin/announcements`, `POST /admin/announcements`,
/// and `PATCH /admin/announcements/{id}/revoke`.
class AdminMessagesTab extends ConsumerStatefulWidget {
  const AdminMessagesTab({
    super.key,
    required this.refreshTick,
    required this.onMutated,
    this.isEn = false,
  });

  final int refreshTick;
  final VoidCallback onMutated;
  final bool isEn;

  @override
  ConsumerState<AdminMessagesTab> createState() => _AdminMessagesTabState();
}

class _AdminMessagesTabState extends ConsumerState<AdminMessagesTab> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _userSearchCtrl = TextEditingController();
  Timer? _userSearchTimer;

  String _type = 'pengumuman';
  String _level = 'info';
  String _audience = 'all';
  List<String> _selectedRoles = ['user'];
  List<Map<String, dynamic>> _selectedUsers = const [];
  List<Map<String, dynamic>> _userResults = const [];
  bool _searchingUsers = false;
  DateTime? _expiresAt;

  bool _sending = false;
  String _formError = '';
  Map<String, String> _fieldErrors = const {};

  // History
  int _page = 1;
  int _lastPage = 1;
  int _perPage = 10;
  int _total = 0;
  int _totalUsers = 0;
  int _adminCount = 0;
  int _userCount = 0;
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _titleCtrl.addListener(() => setState(() {}));
    _bodyCtrl.addListener(() => setState(() {}));
    _userSearchCtrl.addListener(_onUserSearchChanged);
    Future.microtask(_loadHistory);
  }

  @override
  void didUpdateWidget(covariant AdminMessagesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _loadHistory();
    }
  }

  @override
  void dispose() {
    _userSearchTimer?.cancel();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _userSearchCtrl.dispose();
    super.dispose();
  }

  void _onUserSearchChanged() {
    _userSearchTimer?.cancel();
    final q = _userSearchCtrl.text.trim();
    if (q.isEmpty) {
      setState(() {
        _userResults = const [];
        _searchingUsers = false;
      });
      return;
    }
    _userSearchTimer = Timer(const Duration(milliseconds: 280), () async {
      setState(() => _searchingUsers = true);
      try {
        final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
          '/admin/users',
          queryParameters: {'search': q, 'per_page': 8},
        );
        final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
        if (!mounted) return;
        setState(() {
          _userResults = (data['items'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .toList();
          _searchingUsers = false;
        });
      } catch (_) {
        if (mounted) {
          setState(() {
            _userResults = const [];
            _searchingUsers = false;
          });
        }
      }
    });
  }

  Future<void> _loadHistory() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
        '/admin/announcements',
        queryParameters: {'page': _page, 'per_page': 10},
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
        _totalUsers = (summary['total_users'] as num?)?.toInt() ?? 0;
        _adminCount = (summary['admin_count'] as num?)?.toInt() ?? 0;
        _userCount = (summary['user_count'] as num?)?.toInt() ?? 0;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiException.messageOf(
          e,
          fallback: widget.isEn
              ? 'Failed to load messages.'
              : 'Gagal memuat riwayat pesan.',
        );
        _loading = false;
      });
    }
  }

  int get _estimatedRecipients {
    if (_audience == 'all') return _totalUsers;
    if (_audience == 'role') {
      var count = 0;
      if (_selectedRoles.contains('user')) count += _userCount;
      if (_selectedRoles.contains('admin')) count += _adminCount;
      return count;
    }
    return _selectedUsers.length;
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _expiresAt ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _expiresAt ?? now.add(const Duration(hours: 2)),
      ),
    );
    if (time == null || !mounted) return;

    setState(() {
      _expiresAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submitSend() async {
    final isEn = widget.isEn;
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    final recipients = _estimatedRecipients;

    setState(() {
      _formError = '';
      _fieldErrors = const {};
    });

    if (title.isEmpty || body.isEmpty || recipients <= 0) {
      setState(() {
        _formError = isEn
            ? 'Please complete title, message, and target recipients.'
            : 'Lengkapi judul, isi pesan, dan minimal satu target penerima.';
      });
      return;
    }

    if (_expiresAt != null && !_expiresAt!.isAfter(DateTime.now())) {
      setState(() {
        _formError = isEn
            ? 'Expiry time must be in the future.'
            : 'Waktu kedaluwarsa harus di masa depan.';
      });
      return;
    }

    final confirmed = await ConfirmDialog.show(
      context,
      title: isEn ? 'Send Admin Message' : 'Kirim Pesan Admin',
      message: isEn
          ? 'Send "$title" to $recipients user(s)?'
          : 'Kirim "$title" ke $recipients pengguna?',
      confirmLabel: isEn ? 'Send Now' : 'Kirim Sekarang',
      icon: RemixIcons.sendPlane2Line,
      tone: ConfirmDialogTone.primary,
    );
    if (!confirmed || !mounted) return;

    setState(() => _sending = true);
    try {
      await ref.read(dioProvider).post<Map<String, dynamic>>(
        '/admin/announcements',
        data: {
          'type': _type,
          'title': title,
          'body': body,
          'level': _level,
          'audience': _audience,
          'audience_value': _audience == 'role'
              ? _selectedRoles
              : _audience == 'users'
                  ? _selectedUsers
                      .map((u) => (u['id'] as num).toInt())
                      .toList()
                  : null,
          'expires_at': _expiresAt?.toUtc().toIso8601String(),
        },
      );
      if (!mounted) return;
      _titleCtrl.clear();
      _bodyCtrl.clear();
      _userSearchCtrl.clear();
      setState(() {
        _level = 'info';
        _expiresAt = null;
        _selectedUsers = const [];
        _userResults = const [];
        _page = 1;
      });
      ref.read(toastProvider.notifier).success(
            isEn
                ? 'Message sent to $recipients user(s)!'
                : 'Pesan berhasil dikirim ke $recipients pengguna!',
          );
      widget.onMutated();
      _loadHistory();
    } on DioException catch (e) {
      final mapped = ApiException.fromDioException(
        e,
        fallback: isEn ? 'Failed to send message.' : 'Gagal mengirim pesan.',
      );
      if (mounted) {
        setState(() {
          _fieldErrors = mapped.fieldErrors;
          _formError = mapped.message;
        });
        ref.read(toastProvider.notifier).error(mapped.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _formError =
              isEn ? 'Failed to send message.' : 'Gagal mengirim pesan.';
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _revokeItem(Map<String, dynamic> row) async {
    final isEn = widget.isEn;
    final id = (row['id'] as num?)?.toInt() ?? 0;
    final title = row['title']?.toString() ?? '';

    final confirmed = await ConfirmDialog.show(
      context,
      title: isEn ? 'Revoke Message' : 'Tarik Kembali Pesan',
      message: isEn
          ? 'Revoke "$title" so it disappears from user notifications?'
          : 'Tarik "$title" agar tidak lagi tampil di lonceng notifikasi pengguna?',
      confirmLabel: isEn ? 'Revoke' : 'Tarik Pesan',
      icon: RemixIcons.closeCircleLine,
      tone: ConfirmDialogTone.danger,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref
          .read(dioProvider)
          .patch<dynamic>('/admin/announcements/$id/revoke');
      if (!mounted) return;
      ref.read(toastProvider.notifier).success(
            isEn ? 'Message revoked.' : 'Pesan berhasil ditarik.',
          );
      widget.onMutated();
      _loadHistory();
    } catch (e) {
      if (mounted) {
        ref.read(toastProvider.notifier).error(
              ApiException.messageOf(
                e,
                fallback: isEn
                    ? 'Failed to revoke message.'
                    : 'Gagal menarik pesan.',
              ),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;
    final isImportant = _level == 'penting';
    final (IconData pIcon, Color pAccent, Color pSoft, Color pInk) =
        isImportant
            ? (
                RemixIcons.megaphoneLine,
                AppColors.coral500,
                AppColors.coralNotifSoft,
                AppColors.coralNotifInk,
              )
            : _typeMeta(_type);

    final types = <(String key, String label, String desc, IconData icon)>[
      (
        'pengumuman',
        isEn ? 'Announcement' : 'Pengumuman',
        isEn
            ? 'General info, maintenance, or new features'
            : 'Info umum, jadwal maintenance, atau fitur baru',
        RemixIcons.megaphoneLine,
      ),
      (
        'pemberitahuan',
        isEn ? 'Notice' : 'Pemberitahuan',
        isEn
            ? 'Important things users should note'
            : 'Hal yang perlu diperhatikan pengguna',
        RemixIcons.notification3Line,
      ),
      (
        'saran',
        isEn ? 'Tips' : 'Saran / Tips',
        isEn
            ? 'Study tips or how to use features'
            : 'Tips belajar atau cara memakai fitur',
        RemixIcons.lightbulbLine,
      ),
    ];

    final canSend = _titleCtrl.text.trim().isNotEmpty &&
        _bodyCtrl.text.trim().isNotEmpty &&
        _estimatedRecipients > 0 &&
        !_sending;

    final formCard = AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEn ? 'Send New Message' : 'Kirim Pesan Baru',
            style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 2),
          Text(
            isEn
                ? 'Sent one-way to user notification bells (plain text only).'
                : 'Pesan dikirim satu arah ke lonceng notifikasi pengguna (teks biasa tanpa HTML).',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 16),
          if (_formError.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.coralNotifSoft,
                borderRadius: AppRadius.smAll,
                border: Border.all(color: AppColors.coral500, width: 1.5),
              ),
              child: Text(
                _formError,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.coralNotifInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            isEn ? 'Message type' : 'Jenis pesan',
            style: AppTextStyles.label.copyWith(fontSize: 13.5),
          ),
          const SizedBox(height: 8),
          Column(
            children: [
              for (final t in types) ...[
                _TypeOptionCard(
                  label: t.$2,
                  desc: t.$3,
                  icon: t.$4,
                  active: _type == t.$1,
                  accent: _typeMeta(t.$1).$2,
                  soft: _typeMeta(t.$1).$3,
                  ink: _typeMeta(t.$1).$4,
                  onTap: () => setState(() => _type = t.$1),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _titleCtrl,
            label:
                '${isEn ? 'Message title' : 'Judul pesan'} (${_titleCtrl.text.length}/120)',
            hintText: isEn
                ? 'e.g. Scheduled maintenance tonight'
                : 'Contoh: Jadwal pemeliharaan malam ini',
            maxLength: 120,
            errorText: _fieldErrors['title'],
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _bodyCtrl,
            label:
                '${isEn ? 'Message body' : 'Isi pesan'} (${_bodyCtrl.text.length}/1000)',
            hintText: isEn
                ? 'Write a short, clear message...'
                : 'Tulis pesan singkat dan jelas untuk pengguna...',
            maxLines: 4,
            maxLength: 1000,
            errorText: _fieldErrors['body'],
            helperText: isEn
                ? 'Plain text only. HTML tags are stripped automatically.'
                : 'Hanya teks biasa. Tag HTML otomatis dihapus demi keamanan.',
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Priority level' : 'Tingkat pesan',
                    style: AppTextStyles.label.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AdminFilterChip(
                        label: 'Info',
                        active: _level == 'info',
                        onTap: () => setState(() => _level = 'info'),
                      ),
                      const SizedBox(width: 8),
                      AdminFilterChip(
                        label: isEn ? 'Important' : 'Penting',
                        active: _level == 'penting',
                        activeBg: AppColors.dangerButton,
                        onTap: () => setState(() => _level = 'penting'),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Expires (optional)' : 'Kedaluwarsa (opsional)',
                    style: AppTextStyles.label.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        size: AppButtonSize.sm,
                        variant: AppButtonVariant.secondary,
                        icon: RemixIcons.calendarEventLine,
                        onPressed: _pickExpiry,
                        child: Text(
                          _expiresAt != null
                              ? adminFormatDateTime(
                                  _expiresAt!.toIso8601String(),
                                  isEn: isEn,
                                )
                              : (isEn ? 'Set date' : 'Pilih waktu'),
                        ),
                      ),
                      if (_expiresAt != null) ...[
                        const SizedBox(width: 6),
                        IconButton(
                          icon: const Icon(RemixIcons.closeLine, size: 18),
                          onPressed: () => setState(() => _expiresAt = null),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            isEn ? 'Target recipients' : 'Target penerima',
            style: AppTextStyles.label.copyWith(fontSize: 13.5),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AdminFilterChip(
                label: isEn ? 'All users' : 'Semua pengguna',
                active: _audience == 'all',
                onTap: () => setState(() => _audience = 'all'),
              ),
              AdminFilterChip(
                label: isEn ? 'By role' : 'Berdasarkan peran',
                active: _audience == 'role',
                onTap: () => setState(() => _audience = 'role'),
              ),
              AdminFilterChip(
                label: isEn ? 'Specific users' : 'Pengguna tertentu',
                active: _audience == 'users',
                onTap: () => setState(() => _audience = 'users'),
              ),
            ],
          ),
          if (_audience == 'role') ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              children: [
                FilterChip(
                  label: Text('User ($_userCount)'),
                  selected: _selectedRoles.contains('user'),
                  onSelected: (v) => setState(() {
                    _selectedRoles = v
                        ? {..._selectedRoles, 'user'}.toList()
                        : _selectedRoles.where((r) => r != 'user').toList();
                  }),
                ),
                FilterChip(
                  label: Text('Admin ($_adminCount)'),
                  selected: _selectedRoles.contains('admin'),
                  onSelected: (v) => setState(() {
                    _selectedRoles = v
                        ? {..._selectedRoles, 'admin'}.toList()
                        : _selectedRoles.where((r) => r != 'admin').toList();
                  }),
                ),
              ],
            ),
          ],
          if (_audience == 'users') ...[
            const SizedBox(height: 10),
            AppTextField(
              controller: _userSearchCtrl,
              hintText: isEn
                  ? 'Search user by name or email...'
                  : 'Cari pengguna berdasarkan nama/email...',
              prefixIcon: RemixIcons.searchLine,
            ),
            if (_selectedUsers.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final u in _selectedUsers)
                    Chip(
                      label: Text(
                        u['name']?.toString() ?? '',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.navy900,
                        ),
                      ),
                      onDeleted: () => setState(() {
                        _selectedUsers = _selectedUsers
                            .where((e) => e['id'] != u['id'])
                            .toList();
                      }),
                    ),
                ],
              ),
            ],
            if (_searchingUsers)
              const Padding(
                padding: EdgeInsets.all(8),
                child: LoadingSpinner(text: ''),
              )
            else if (_userResults.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.systemSoft,
                  borderRadius: AppRadius.smAll,
                  border: Border.all(color: AppColors.line, width: 1.5),
                ),
                child: Column(
                  children: [
                    for (final u in _userResults)
                      ListTile(
                        dense: true,
                        title: Text(
                          u['name']?.toString() ?? '',
                          style: AppTextStyles.label.copyWith(fontSize: 13.5),
                        ),
                        subtitle: Text(
                          u['email']?.toString() ?? '',
                          style: AppTextStyles.caption,
                        ),
                        trailing: Icon(
                          _selectedUsers.any((s) => s['id'] == u['id'])
                              ? RemixIcons.checkLine
                              : RemixIcons.addLine,
                          color: AppColors.blue600,
                        ),
                        onTap: () {
                          if (!_selectedUsers.any((s) => s['id'] == u['id'])) {
                            setState(() {
                              _selectedUsers = [..._selectedUsers, u];
                            });
                          }
                        },
                      ),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              AdminPill.info(
                isEn
                    ? 'Estimated recipients: $_estimatedRecipients users'
                    : 'Estimasi penerima: $_estimatedRecipients pengguna',
              ),
              AppButton(
                size: AppButtonSize.sm,
                icon: RemixIcons.sendPlane2Line,
                loading: _sending,
                onPressed: canSend ? _submitSend : null,
                child: Text(isEn ? 'Send Message' : 'Kirim Pesan'),
              ),
            ],
          ),
        ],
      ),
    );

    final previewCard = AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? 'Notification Card Preview' : 'Pratinjau Kartu Notifikasi',
            style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 2),
          Text(
            isEn
                ? 'How the message looks inside the notification bell'
                : 'Tampilan pesan di lonceng notifikasi pengguna',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.smAll,
              border: Border.all(color: pAccent, width: 2),
              boxShadow: AppShadows.hardOffset(AppColors.lineStrong, 3),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: pSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: pAccent, width: 1.5),
                  ),
                  child: Icon(pIcon, size: 18, color: pInk),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          AdminPill(
                            label: _typeLabel(_type, isEn),
                            bg: pSoft,
                            fg: pInk,
                          ),
                          if (isImportant)
                            AdminPill.danger(isEn ? 'Important' : 'Penting'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _titleCtrl.text.trim().isNotEmpty
                            ? _titleCtrl.text.trim()
                            : (isEn
                                ? 'Message title appears here'
                                : 'Judul pesan akan tampil di sini'),
                        style: AppTextStyles.label.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _bodyCtrl.text.trim().isNotEmpty
                            ? _bodyCtrl.text.trim()
                            : (isEn
                                ? 'Your message body will appear inside this card.'
                                : 'Isi pesan yang kamu tulis akan terlihat di kartu ini.'),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isEn ? 'Just now' : 'Baru saja',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final historyCard = AppCard(
      padding: AppCardPadding.none,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn ? 'Message History' : 'Riwayat Pesan',
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                      ),
                      Text(
                        isEn
                            ? 'Sent announcements and read statistics'
                            : 'Daftar pesan yang pernah dikirim admin',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                Text(
                  isEn ? 'Total $_total' : 'Total $_total pesan',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: LoadingSpinner(
                  text: isEn ? 'Loading history...' : 'Memuat riwayat...',
                ),
              ),
            )
          else if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: AdminErrorBox(
                message: _error,
                onRetry: _loadHistory,
                isEn: isEn,
              ),
            )
          else if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: EmptyState(
                title: isEn ? 'No messages sent yet' : 'Belum ada pesan terkirim',
                description: isEn
                    ? 'Announcements you send will appear here.'
                    : 'Pengumuman yang dikirim akan tampil di sini.',
                visual: const NotiMascot(
                  expression: NotiExpression.tidur,
                  size: 64,
                  decorative: true,
                ),
              ),
            )
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(14),
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final row = _items[i];
                final status = row['status']?.toString() ?? 'active';
                final rowType = row['type']?.toString() ?? 'pengumuman';
                final rowLevel = row['level']?.toString() ?? 'info';
                final statusPill = switch (status) {
                  'active' => AdminPill.success(isEn ? 'Active' : 'Aktif'),
                  'revoked' => AdminPill.danger(isEn ? 'Revoked' : 'Ditarik'),
                  _ => AdminPill.muted(isEn ? 'Expired' : 'Kedaluwarsa'),
                };

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.smAll,
                    border: Border.all(color: AppColors.line, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          AdminPill(
                            label: _typeLabel(rowType, isEn),
                            bg: _typeMeta(rowType).$3,
                            fg: _typeMeta(rowType).$4,
                          ),
                          if (rowLevel == 'penting')
                            AdminPill.danger(isEn ? 'Important' : 'Penting'),
                          statusPill,
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        row['title']?.toString() ?? '',
                        style: AppTextStyles.label.copyWith(fontSize: 14.5),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            '${row['read_count'] ?? 0}/${row['recipients_count'] ?? 0} ${isEn ? 'read' : 'dibaca'}',
                            style: AppTextStyles.caption,
                          ),
                          Text(
                            adminFormatDateTime(
                              row['created_at']?.toString(),
                              isEn: isEn,
                            ),
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                      if (status == 'active') ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: AppButton(
                            size: AppButtonSize.sm,
                            variant: AppButtonVariant.danger,
                            onPressed: () => _revokeItem(row),
                            child: Text(isEn ? 'Revoke' : 'Tarik'),
                          ),
                        ),
                      ],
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
              itemLabel: isEn ? 'messages' : 'pesan',
              isEn: isEn,
              onPageChange: (next) {
                _page = next;
                _loadHistory();
              },
            ),
          ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: formCard),
                  const SizedBox(width: 18),
                  Expanded(flex: 4, child: previewCard),
                ],
              )
            else ...[
              formCard,
              const SizedBox(height: 16),
              previewCard,
            ],
            const SizedBox(height: 18),
            historyCard,
          ],
        );
      },
    );
  }
}

class _TypeOptionCard extends StatelessWidget {
  const _TypeOptionCard({
    required this.label,
    required this.desc,
    required this.icon,
    required this.active,
    required this.accent,
    required this.soft,
    required this.ink,
    required this.onTap,
  });

  final String label;
  final String desc;
  final IconData icon;
  final bool active;
  final Color accent;
  final Color soft;
  final Color ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.smAll,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: active ? soft : AppColors.surface,
          borderRadius: AppRadius.smAll,
          border: Border.all(
            color: active ? accent : AppColors.line,
            width: active ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: active ? AppColors.surface : soft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accent, width: 1.2),
              ),
              child: Icon(icon, size: 17, color: ink),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.label.copyWith(fontSize: 13.5)),
                  Text(desc, style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

(IconData, Color, Color, Color) _typeMeta(String key) => switch (key) {
      'pemberitahuan' => (
          RemixIcons.notification3Line,
          AppColors.sun400,
          AppColors.amberNotifSoft,
          AppColors.amberNotifInk,
        ),
      'saran' => (
          RemixIcons.lightbulbLine,
          AppColors.mint500,
          AppColors.mintNotifSoft,
          AppColors.mintNotifInk,
        ),
      _ => (
          RemixIcons.megaphoneLine,
          AppColors.blue600,
          AppColors.blue100,
          AppColors.blue600,
        ),
    };

String _typeLabel(String key, bool isEn) => switch (key) {
      'pemberitahuan' => isEn ? 'Notice' : 'Pemberitahuan',
      'saran' => isEn ? 'Tips' : 'Saran / Tips',
      _ => isEn ? 'Announcement' : 'Pengumuman',
    };
