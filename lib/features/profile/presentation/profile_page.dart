import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/storage/prefs_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_badge.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_controller.dart';

/// Pixel-faithful mobile & responsive port of `frontend/src/user/Profile.jsx`
/// matching `profil.png`.
///
/// - Refreshes identity from `GET /api/user`.
/// - Notification toggles are persisted locally per user via `shared_preferences`.
/// - Name edit and password change are shown disabled ("Segera hadir") since
///   backend endpoints are not yet available.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool _calendarReminders = true;
  bool _collabInvites = true;
  bool _notifSaved = false;
  bool _prefsLoaded = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadInitial);
  }

  Future<void> _loadInitial() async {
    _readLocalPrefs();
    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>('/user');
      final rawUser = res.data?['user'];
      if (mounted && rawUser is Map<String, dynamic>) {
        await ref
            .read(authControllerProvider.notifier)
            .updateCachedUser(UserModel.fromJson(rawUser));
        _readLocalPrefs();
      }
    } catch (_) {
      // Keep cached user visible when offline or unreachable.
    }
  }

  void _readLocalPrefs() {
    final userId = ref.read(authControllerProvider).user?.id;
    final raw = ref
        .read(prefsStorageProvider)
        .getString(ApiConstants.profileNotifPrefsKey(userId));
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          setState(() {
            _calendarReminders = decoded['calendarReminders'] is bool
                ? decoded['calendarReminders'] as bool
                : true;
            _collabInvites = decoded['collabInvites'] is bool
                ? decoded['collabInvites'] as bool
                : true;
            _prefsLoaded = true;
          });
          return;
        }
      } catch (_) {
        // Fallback to defaults.
      }
    }
    if (!_prefsLoaded && mounted) {
      setState(() => _prefsLoaded = true);
    }
  }

  Future<void> _togglePref({
    required bool isCalendar,
    required bool value,
  }) async {
    final nextCal = isCalendar ? value : _calendarReminders;
    final nextCollab = isCalendar ? _collabInvites : value;
    setState(() {
      _calendarReminders = nextCal;
      _collabInvites = nextCollab;
      _notifSaved = true;
    });

    final userId = ref.read(authControllerProvider).user?.id;
    await ref.read(prefsStorageProvider).setString(
          ApiConstants.profileNotifPrefsKey(userId),
          jsonEncode({
            'calendarReminders': nextCal,
            'collabInvites': nextCollab,
          }),
        );
  }

  Future<void> _confirmLogout() async {
    final isEn = ref.read(languageProvider) == AppLanguage.en;
    final ok = await ConfirmDialog.show(
      context,
      title: isEn ? 'Log Out' : 'Keluar dari Akun',
      message: isEn
          ? 'Are you sure you want to log out from Smart Noted?'
          : 'Apakah kamu yakin ingin keluar dari akun Smart Noted?',
      confirmLabel: isEn ? 'Log Out' : 'Keluar',
      icon: RemixIcons.logoutBoxRLine,
      tone: ConfirmDialogTone.danger,
    );
    if (ok && mounted) {
      await ref.read(authControllerProvider.notifier).logout();
      if (mounted) context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = ref.watch(languageProvider) == AppLanguage.en;
    final user = ref.watch(authControllerProvider).user;
    final displayName = (user?.displayName.isNotEmpty == true)
        ? user!.displayName
        : (isEn ? 'Student' : 'Mahasiswa');
    final email = user?.email ?? '';
    final initials = user?.initials ?? 'SN';
    final roleLabel = user?.isAdmin == true
        ? 'Admin'
        : (isEn ? 'Student' : 'Mahasiswa');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        final hPad = isWide ? 24.0 : AppSpacing.pagePadding;

        final securityCard = AppCard(
          padding: AppCardPadding.md,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _TopicIconBox(
                    icon: RemixIcons.lock2Line,
                    bg: AppColors.blue100,
                    fg: AppColors.blue600,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn ? 'Security' : 'Keamanan',
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isEn
                              ? 'Your account is protected by a password. Change it regularly to stay safe.'
                              : 'Akunmu dilindungi password. Ganti secara berkala agar tetap aman.',
                          style: AppTextStyles.small,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppButton(
                    size: AppButtonSize.sm,
                    variant: AppButtonVariant.secondary,
                    onPressed: null,
                    child: Text(isEn ? 'Change password' : 'Ganti password'),
                  ),
                  Text(
                    isEn ? 'Coming soon' : 'Segera hadir',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _confirmLogout,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.dangerDark,
                      minimumSize: const Size(44, 44),
                    ),
                    icon: const Icon(RemixIcons.logoutBoxRLine, size: 18),
                    label: Text(
                      isEn ? 'Log out' : 'Keluar dari akun',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.dangerDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        final notifCard = AppCard(
          padding: AppCardPadding.md,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _TopicIconBox(
                    icon: RemixIcons.notification3Line,
                    bg: AppColors.amberNotifSoft,
                    fg: AppColors.sunInk,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn ? 'Notifications' : 'Notifikasi',
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isEn
                              ? 'Choose the reminders you want to receive.'
                              : 'Atur jenis pengingat yang ingin kamu terima.',
                          style: AppTextStyles.small,
                        ),
                      ],
                    ),
                  ),
                  if (_notifSaved)
                    AppBadge(
                      label: isEn ? 'Saved' : 'Tersimpan',
                      icon: RemixIcons.checkLine,
                      backgroundColor: AppColors.mintNotifSoft,
                      textColor: AppColors.mintNotifInk,
                      borderColor: AppColors.mint500,
                      fontSize: 11,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              _NotifSwitchRow(
                title: isEn
                    ? 'Calendar task reminders'
                    : 'Pengingat tugas kalender',
                subtitle: isEn
                    ? 'Receive reminders before due dates in Calendar.'
                    : 'Terima pengingat sebelum tenggat tugas di Kalender.',
                value: _calendarReminders,
                onChanged: (v) => _togglePref(isCalendar: true, value: v),
              ),
              const Divider(height: 24, color: AppColors.line),
              _NotifSwitchRow(
                title: isEn
                    ? 'Collaboration room invites'
                    : 'Undangan ruang kolaborasi',
                subtitle: isEn
                    ? 'Get notified when invited to a study room.'
                    : 'Terima pemberitahuan saat kamu diundang ke ruang diskusi.',
                value: _collabInvites,
                onChanged: (v) => _togglePref(isCalendar: false, value: v),
              ),
            ],
          ),
        );

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, isWide ? 28 : 20, hPad, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card matching profil.png
                  AppCard(
                    backgroundColor: AppColors.blueIce,
                    borderColor: AppColors.lineStrong,
                    padding: AppCardPadding.none,
                    customPadding: EdgeInsets.symmetric(
                      horizontal: isWide ? 28 : 20,
                      vertical: isWide ? 22 : 18,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEn ? 'Profile' : 'Profil',
                                style: AppTextStyles.displayMd.copyWith(
                                  fontSize: isWide ? 32 : 26,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isEn
                                    ? 'Manage your identity, security, and account preferences.'
                                    : 'Kelola identitas, keamanan, dan preferensi akunmu.',
                                style: AppTextStyles.bodyMuted,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const NotiMascot(
                          expression: NotiExpression.senang,
                          size: 68,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Identity Card with pastel cover banner & overlapping avatar
                  AppCard(
                    padding: AppCardPadding.none,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md - 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 112,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  height: 92,
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.blueIce,
                                        AppColors.blue100,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    border: Border(
                                      bottom: BorderSide(
                                        color: AppColors.line,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 18,
                                  left: isWide ? 260 : 140,
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.mintBlob
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 38,
                                  right: isWide ? 220 : 60,
                                  child: Transform.rotate(
                                    angle: -0.2,
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: AppColors.sunBlob
                                            .withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: -20,
                                  right: -10,
                                  child: Container(
                                    width: 110,
                                    height: 110,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.dashboardBlob
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 20,
                                  bottom: -24,
                                  child: Container(
                                    width: 82,
                                    height: 82,
                                    decoration: BoxDecoration(
                                      color: AppColors.violet500,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.surface,
                                        width: 4,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: AppColors.navy900,
                                          spreadRadius: 2,
                                          blurRadius: 0,
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      initials,
                                      style: AppTextStyles.displayMd.copyWith(
                                        color: AppColors.surface,
                                        fontSize: 30,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    alignment: WrapAlignment.end,
                                    children: [
                                      AppButton(
                                        size: AppButtonSize.sm,
                                        variant: AppButtonVariant.secondary,
                                        onPressed: null,
                                        child: Text(
                                          isEn ? 'Edit name' : 'Ubah nama',
                                        ),
                                      ),
                                      AppBadge(
                                        label: isEn
                                            ? 'Coming soon'
                                            : 'Segera hadir',
                                        backgroundColor: AppColors.systemSoft,
                                        textColor: AppColors.muted,
                                        fontSize: 11,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  displayName,
                                  style: AppTextStyles.displaySm.copyWith(
                                    fontSize: 22,
                                  ),
                                ),
                                if (email.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(email, style: AppTextStyles.small),
                                ],
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    AppBadge(
                                      label: roleLabel,
                                      backgroundColor: user?.isAdmin == true
                                          ? AppColors.adminSoft
                                          : AppColors.blue100,
                                      textColor: user?.isAdmin == true
                                          ? AppColors.navy800
                                          : AppColors.blue600,
                                    ),
                                    if (user?.isEmailVerified == true)
                                      AppBadge(
                                        label: isEn
                                            ? 'Verified'
                                            : 'Terverifikasi',
                                        icon: RemixIcons.verifiedBadgeLine,
                                        backgroundColor:
                                            AppColors.mintNotifSoft,
                                        textColor: AppColors.mintNotifInk,
                                        borderColor: AppColors.mint500,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: securityCard),
                        const SizedBox(width: 20),
                        Expanded(child: notifCard),
                      ],
                    )
                  else ...[
                    securityCard,
                    const SizedBox(height: 16),
                    notifCard,
                  ],

                  const SizedBox(height: 20),

                  // Privacy bar card
                  AppCard(
                    padding: AppCardPadding.md,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 12,
                      spacing: 12,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isWide ? 600 : double.infinity,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const _TopicIconBox(
                                icon: RemixIcons.shieldCheckLine,
                                bg: AppColors.mintNotifSoft,
                                fg: AppColors.mintDark,
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isEn ? 'Privacy' : 'Privasi',
                                      style: AppTextStyles.cardTitle
                                          .copyWith(fontSize: 17),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isEn
                                          ? 'Your notes and files can only be accessed by you.'
                                          : 'Catatan dan file kamu hanya bisa diakses olehmu.',
                                      style: AppTextStyles.small,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.cloud),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isEn ? 'View my files' : 'Lihat file saya',
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.blue600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                RemixIcons.arrowRightSLine,
                                size: 18,
                                color: AppColors.blue600,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text(
                    isEn
                        ? 'Smart Noted · Notes, tasks, and collaboration platform for students'
                        : 'Smart Noted · Platform catatan, tugas, dan kolaborasi untuk mahasiswa',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopicIconBox extends StatelessWidget {
  const _TopicIconBox({
    required this.icon,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Icon(icon, size: 22, color: fg),
    );
  }
}

class _NotifSwitchRow extends StatelessWidget {
  const _NotifSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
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
        const SizedBox(width: 12),
        Switch(
          value: value,
          activeThumbColor: AppColors.surface,
          activeTrackColor: AppColors.blue600,
          inactiveThumbColor: AppColors.surface,
          inactiveTrackColor: AppColors.lineStrong,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
