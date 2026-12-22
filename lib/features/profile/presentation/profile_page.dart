import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/profile_repository.dart';
import 'widgets/profile_identity_card.dart';
import 'widgets/profile_settings_cards.dart';

/// Pixel-faithful mobile & responsive port of `frontend/src/user/Profile.jsx`
/// matching `profil.png`.
///
/// - Refreshes identity from `GET /api/user` via [ProfileRepository].
/// - Notification toggles are persisted locally per user via `shared_preferences`.
/// - Name edit and password change are shown disabled ("Segera hadir") since
///   backend endpoints are not yet available.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  ProfileNotifPrefs _prefs = const ProfileNotifPrefs();
  bool _notifSaved = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadInitial);
  }

  Future<void> _loadInitial() async {
    _readLocalPrefs();
    try {
      final fresh = await ref
          .read(profileRepositoryProvider)
          .fetchCurrentUser();
      if (mounted && fresh != null) {
        await ref.read(authControllerProvider.notifier).updateCachedUser(fresh);
        _readLocalPrefs();
      }
    } catch (_) {
      // Keep cached user visible when offline or unreachable.
    }
  }

  void _readLocalPrefs() {
    final userId = ref.read(authControllerProvider).user?.id;
    final loaded = ref.read(profileRepositoryProvider).readNotifPrefs(userId);
    if (mounted) {
      setState(() => _prefs = loaded);
    }
  }

  Future<void> _togglePref({
    required bool isCalendar,
    required bool value,
  }) async {
    final next = ProfileNotifPrefs(
      calendarReminders: isCalendar ? value : _prefs.calendarReminders,
      collabInvites: isCalendar ? _prefs.collabInvites : value,
    );
    setState(() {
      _prefs = next;
      _notifSaved = true;
    });

    final userId = ref.read(authControllerProvider).user?.id;
    await ref.read(profileRepositoryProvider).writeNotifPrefs(userId, next);
  }

  Future<void> _confirmLogout() async {
    final t = AppStrings.of(ref.read(languageProvider));
    final ok = await ConfirmDialog.show(
      context,
      title: t.profileLogOutTitle,
      message: t.profileLogOutMessage,
      confirmLabel: t.profileLogOutConfirm,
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
    final t = AppStrings.of(ref.watch(languageProvider));
    final user = ref.watch(authControllerProvider).user;
    final displayName = (user?.displayName.isNotEmpty == true)
        ? user!.displayName
        : t.profileDefaultName;
    final email = user?.email ?? '';
    final initials = user?.initials ?? 'SN';
    final isAdmin = user?.isAdmin == true;
    final roleLabel = isAdmin ? t.profileRoleAdmin : t.profileRoleStudent;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        final isDesktop = constraints.maxWidth >= 900;
        final hPad = isWide ? 24.0 : AppSpacing.pagePadding;

        final securityCard = ProfileSecurityCard(
          t: t,
          onLogoutTap: _confirmLogout,
        );

        final notifCard = ProfileNotificationsCard(
          t: t,
          notifSaved: _notifSaved,
          calendarReminders: _prefs.calendarReminders,
          collabInvites: _prefs.collabInvites,
          onToggleCalendar: (v) => _togglePref(isCalendar: true, value: v),
          onToggleCollab: (v) => _togglePref(isCalendar: false, value: v),
        );

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, isWide ? 28 : 20, hPad, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                                t.profileTitle,
                                style: AppTextStyles.displayMd.copyWith(
                                  fontSize: isWide ? 32 : 26,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.profileSubtitle,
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
                  ProfileIdentityCard(
                    t: t,
                    isWide: isWide,
                    isDesktop: isDesktop,
                    displayName: displayName,
                    email: email,
                    initials: initials,
                    roleLabel: roleLabel,
                    isAdmin: isAdmin,
                    isEmailVerified: user?.isEmailVerified == true,
                  ),
                  const SizedBox(height: 20),
                  if (isWide)
                    isDesktop
                        ? IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: securityCard),
                                const SizedBox(width: 20),
                                Expanded(child: notifCard),
                              ],
                            ),
                          )
                        : Row(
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
                  ProfilePrivacyCard(
                    t: t,
                    isWide: isWide,
                    onOpenCloud: () => context.go(AppRoutes.cloud),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    t.profileFooterTagline,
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
