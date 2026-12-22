import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_icons.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/toast.dart';
import '../data/admin_repository.dart';
import 'admin_messages_controller.dart';
import 'widgets/admin_message_form.dart';
import 'widgets/admin_message_history_list.dart';
import 'widgets/admin_message_preview_card.dart';
import 'widgets/admin_message_widgets.dart';

class AdminMessagesTab extends ConsumerStatefulWidget {
  const AdminMessagesTab({
    super.key,
    required this.refreshTick,
    required this.onMutated,
    required this.isEn,
    required this.isDesktop,
  });

  final int refreshTick;
  final VoidCallback onMutated;
  final bool isEn;
  final bool isDesktop;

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

  String _formError = '';
  Map<String, String> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _titleCtrl.addListener(() => setState(() {}));
    _bodyCtrl.addListener(() => setState(() {}));
    _userSearchCtrl.addListener(_onUserSearchChanged);
    Future.microtask(
      () => ref.read(adminMessagesControllerProvider.notifier).loadHistory(),
    );
  }

  @override
  void didUpdateWidget(covariant AdminMessagesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      ref.read(adminMessagesControllerProvider.notifier).loadHistory();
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
        final data = await ref
            .read(adminRepositoryProvider)
            .getUsers(search: q);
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
    final s = AppStrings.of(widget.isEn ? AppLanguage.en : AppLanguage.id);
    final controllerState = ref.read(adminMessagesControllerProvider);
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();

    final recipients = controllerState.getEstimatedRecipients(
      _audience,
      _selectedRoles,
      _selectedUsers.length,
    );

    setState(() {
      _formError = '';
      _fieldErrors = const {};
    });

    if (title.isEmpty || body.isEmpty || recipients <= 0) {
      setState(() => _formError = s.adminCompleteFormError);
      return;
    }

    if (_expiresAt != null && !_expiresAt!.isAfter(DateTime.now())) {
      setState(() => _formError = s.adminExpiryInFutureError);
      return;
    }

    final confirmed = await ConfirmDialog.show(
      context,
      title: s.adminSendConfirmTitle,
      message: s.adminSendConfirmMsg(title, recipients),
      confirmLabel: s.adminSendNow,
      icon: RemixIcons.sendPlane2Line,
      tone: ConfirmDialogTone.primary,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(adminMessagesControllerProvider.notifier).sendMessage({
        'type': _type,
        'title': title,
        'body': body,
        'level': _level,
        'audience': _audience,
        'audience_value': _audience == 'role'
            ? _selectedRoles
            : _audience == 'users'
            ? _selectedUsers.map((u) => (u['id'] as num).toInt()).toList()
            : null,
        'expires_at': _expiresAt?.toUtc().toIso8601String(),
      });
      if (!mounted) return;
      _titleCtrl.clear();
      _bodyCtrl.clear();
      _userSearchCtrl.clear();
      setState(() {
        _level = 'info';
        _expiresAt = null;
        _selectedUsers = const [];
        _userResults = const [];
      });
      ref.read(toastProvider.notifier).success(s.adminMessageSent(recipients));
      widget.onMutated();
    } on DioException catch (e) {
      final mapped = ApiException.fromDioException(
        e,
        fallback: s.adminFailedSendMessage,
      );
      if (mounted) {
        setState(() {
          _fieldErrors = mapped.fieldErrors;
          _formError = mapped.message;
        });
        ref.read(toastProvider.notifier).error(mapped.message);
      }
    } catch (_) {
      if (mounted) setState(() => _formError = s.adminFailedSendMessage);
    }
  }

  Future<void> _revokeItem(Map<String, dynamic> row) async {
    final s = AppStrings.of(widget.isEn ? AppLanguage.en : AppLanguage.id);
    final id = (row['id'] as num?)?.toInt() ?? 0;
    final title = row['title']?.toString() ?? '';

    final confirmed = await ConfirmDialog.show(
      context,
      title: s.adminRevokeConfirmTitle,
      message: s.adminRevokeConfirmMsg(title),
      confirmLabel: s.adminRevoke,
      icon: RemixIcons.closeCircleLine,
      tone: ConfirmDialogTone.danger,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref
          .read(adminMessagesControllerProvider.notifier)
          .revokeMessage(id);
      if (!mounted) return;
      ref.read(toastProvider.notifier).success(s.adminMessageRevoked);
      widget.onMutated();
    } catch (e) {
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .error(
              ApiException.messageOf(e, fallback: s.adminFailedRevokeMessage),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEn;
    final s = AppStrings.of(isEn ? AppLanguage.en : AppLanguage.id);
    final controllerState = ref.watch(adminMessagesControllerProvider);

    final recipients = controllerState.getEstimatedRecipients(
      _audience,
      _selectedRoles,
      _selectedUsers.length,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = widget.isDesktop;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: AppCard(
                      padding: AppCardPadding.md,
                      child: AdminMessageForm(
                        s: s,
                        isEn: isEn,
                        formError: _formError,
                        fieldErrors: _fieldErrors,
                        type: _type,
                        onTypeChange: (val) => setState(() => _type = val),
                        titleCtrl: _titleCtrl,
                        bodyCtrl: _bodyCtrl,
                        level: _level,
                        onLevelChange: (val) => setState(() => _level = val),
                        expiresAt: _expiresAt,
                        onPickExpiry: _pickExpiry,
                        onClearExpiry: () => setState(() => _expiresAt = null),
                        audience: _audience,
                        onAudienceChange: (val) =>
                            setState(() => _audience = val),
                        selectedRoles: _selectedRoles,
                        onRolesChange: (val) =>
                            setState(() => _selectedRoles = val),
                        userSearchCtrl: _userSearchCtrl,
                        selectedUsers: _selectedUsers,
                        onRemoveUser: (id) => setState(() {
                          _selectedUsers = _selectedUsers
                              .where((u) => u['id'] != id)
                              .toList();
                        }),
                        searchingUsers: _searchingUsers,
                        userResults: _userResults,
                        onSelectUser: (u) {
                          if (!_selectedUsers.any((s) => s['id'] == u['id'])) {
                            setState(
                              () => _selectedUsers = [..._selectedUsers, u],
                            );
                          }
                        },
                        estimatedRecipients: recipients,
                        sending: controllerState.sending,
                        onSend: _submitSend,
                        userCount: controllerState.userCount,
                        adminCount: controllerState.adminCount,
                        typeMeta: adminMessageTypeMeta,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 4,
                    child: AppCard(
                      padding: AppCardPadding.md,
                      child: AdminMessagePreviewCard(
                        s: s,
                        isEn: isEn,
                        type: _type,
                        title: _titleCtrl.text.trim(),
                        body: _bodyCtrl.text.trim(),
                        level: _level,
                        typeMeta: adminMessageTypeMeta,
                        typeLabel: adminMessageTypeLabel,
                      ),
                    ),
                  ),
                ],
              )
            else ...[
              AppCard(
                padding: AppCardPadding.md,
                child: AdminMessageForm(
                  s: s,
                  isEn: isEn,
                  formError: _formError,
                  fieldErrors: _fieldErrors,
                  type: _type,
                  onTypeChange: (val) => setState(() => _type = val),
                  titleCtrl: _titleCtrl,
                  bodyCtrl: _bodyCtrl,
                  level: _level,
                  onLevelChange: (val) => setState(() => _level = val),
                  expiresAt: _expiresAt,
                  onPickExpiry: _pickExpiry,
                  onClearExpiry: () => setState(() => _expiresAt = null),
                  audience: _audience,
                  onAudienceChange: (val) => setState(() => _audience = val),
                  selectedRoles: _selectedRoles,
                  onRolesChange: (val) => setState(() => _selectedRoles = val),
                  userSearchCtrl: _userSearchCtrl,
                  selectedUsers: _selectedUsers,
                  onRemoveUser: (id) => setState(() {
                    _selectedUsers = _selectedUsers
                        .where((u) => u['id'] != id)
                        .toList();
                  }),
                  searchingUsers: _searchingUsers,
                  userResults: _userResults,
                  onSelectUser: (u) {
                    if (!_selectedUsers.any((s) => s['id'] == u['id'])) {
                      setState(() => _selectedUsers = [..._selectedUsers, u]);
                    }
                  },
                  estimatedRecipients: recipients,
                  sending: controllerState.sending,
                  onSend: _submitSend,
                  userCount: controllerState.userCount,
                  adminCount: controllerState.adminCount,
                  typeMeta: adminMessageTypeMeta,
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: AppCardPadding.md,
                child: AdminMessagePreviewCard(
                  s: s,
                  isEn: isEn,
                  type: _type,
                  title: _titleCtrl.text.trim(),
                  body: _bodyCtrl.text.trim(),
                  level: _level,
                  typeMeta: adminMessageTypeMeta,
                  typeLabel: adminMessageTypeLabel,
                ),
              ),
            ],
            SizedBox(height: widget.isDesktop ? 16 : 18),
            AppCard(
              padding: AppCardPadding.none,
              child: AdminMessageHistoryList(
                s: s,
                isEn: isEn,
                loading: controllerState.loading,
                error: controllerState.error,
                items: controllerState.items,
                total: controllerState.total,
                page: controllerState.page,
                lastPage: controllerState.lastPage,
                perPage: controllerState.perPage,
                onRetry: () => ref
                    .read(adminMessagesControllerProvider.notifier)
                    .loadHistory(),
                onRevoke: _revokeItem,
                onPageChange: (next) => ref
                    .read(adminMessagesControllerProvider.notifier)
                    .loadHistory(page: next),
                typeMeta: adminMessageTypeMeta,
                typeLabel: adminMessageTypeLabel,
              ),
            ),
          ],
        );
      },
    );
  }
}
