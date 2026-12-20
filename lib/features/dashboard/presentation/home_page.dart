import 'dart:math' as math;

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
import '../../../shared/widgets/app_badge.dart';
import '../../../shared/widgets/app_brand.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_footer.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../auth/presentation/auth_drawer.dart';

/// Pixel-faithful mobile & responsive port of `frontend/src/dashboard/Home.jsx`
/// and `Home.module.css` matching `landing-page-smart-noted.png`.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.initialAuthMode});

  final String? initialAuthMode;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollCtrl = ScrollController();
  final _featuresKey = GlobalKey();
  final _stepsKey = GlobalKey();
  String? _authMode;
  String? _registeredEmail;
  String? _registerSuccess;

  @override
  void initState() {
    super.initState();
    _authMode = widget.initialAuthMode;
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialAuthMode != oldWidget.initialAuthMode &&
        widget.initialAuthMode != _authMode) {
      setState(() => _authMode = widget.initialAuthMode);
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _openAuth(String mode) {
    setState(() {
      _authMode = mode;
      if (mode != 'login') {
        _registeredEmail = null;
        _registerSuccess = null;
      }
    });
    context.go('${AppRoutes.home}?auth=$mode');
  }

  void _closeAuth() {
    setState(() {
      _authMode = null;
      _registeredEmail = null;
      _registerSuccess = null;
    });
    context.go(AppRoutes.home);
  }

  void _switchAuthMode(
    String nextMode, {
    String? email,
    String? successMessage,
  }) {
    setState(() {
      _authMode = nextMode;
      _registeredEmail = email;
      _registerSuccess = successMessage;
    });
    context.go('${AppRoutes.home}?auth=$nextMode');
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final isEn = t.isEn;

    final features = [
      (
        tag: isEn ? 'Schedule' : 'Jadwal',
        title: isEn ? 'Task Calendar' : 'Kalender Tugas',
        text: isEn
            ? 'Track every deadline in one clean monthly view. Never miss a submission again!'
            : 'Catat deadline kuliahmu dan lihat semua tugas dalam satu pandangan rapi. Gak ada lagi tugas yang terlewat!',
        bg: const Color(0xFFF4F7FF),
        accent: AppColors.blue600,
        iconBg: AppColors.blue100,
        tagBg: AppColors.blue100,
        tagFg: AppColors.blue600,
        icon: RemixIcons.calendarTodoLine,
        expression: NotiExpression.semangat,
      ),
      (
        tag: isEn ? 'Storage' : 'Arsip',
        title: isEn ? 'Material Cloud' : 'Cloud Materi',
        text: isEn
            ? 'Keep PDF modules, whiteboard photos, and key handouts safe. Find files in seconds!'
            : 'Simpan modul PDF, foto papan tulis, sampai catatan penting. Cari file jadi secepat kilat!',
        bg: const Color(0xFFFFF9EE),
        accent: AppColors.sun400,
        iconBg: const Color(0xFFFFF4E3),
        tagBg: AppColors.sunTint,
        tagFg: AppColors.amberNotifInk,
        icon: RemixIcons.cloudLine,
        expression: NotiExpression.senang,
      ),
      (
        tag: isEn ? 'Teamwork' : 'Bareng Teman',
        title: isEn ? 'Study Rooms' : 'Ruang Kolaborasi',
        text: isEn
            ? 'Make group projects fun. Share a room code, chat live, and finish missions together.'
            : 'Kerja kelompok makin seru. Bagikan kode room, diskusi di chat, dan selesaikan misi bareng teman.',
        bg: const Color(0xFFF0FCF7),
        accent: AppColors.mint500,
        iconBg: const Color(0xFFE3FFF5),
        tagBg: const Color(0xFFD7F7EA),
        tagFg: const Color(0xFF0B6E4F),
        icon: RemixIcons.groupLine,
        expression: NotiExpression.semangat,
      ),
      (
        tag: isEn ? 'Coming Soon' : 'Segera Hadir',
        title: isEn ? 'Smart Notes' : 'Catatan Pintar',
        text: isEn
            ? 'Write lecture notes in a simple editor. Pin, tag, and link straight to your Cloud files.'
            : 'Tulis materi kuliah dengan editor simpel. Bisa di-pin, dikasih tag, dan terhubung langsung ke file Cloud-mu.',
        bg: const Color(0xFFF7F4FF),
        accent: AppColors.violet500,
        iconBg: const Color(0xFFF3EFFF),
        tagBg: const Color(0xFFEAE4FF),
        tagFg: const Color(0xFF4D2EC9),
        icon: RemixIcons.bookOpenLine,
        expression: NotiExpression.senang,
      ),
    ];

    final steps = [
      (
        num: '1',
        title: isEn ? 'Create an Account' : 'Buat Akun',
        text: isEn
            ? 'Takes just 30 seconds. Noti is ready to welcome you!'
            : 'Cuma butuh 30 detik. Noti siap nyambut kamu!',
      ),
      (
        num: '2',
        title: isEn ? 'Add Your Study Data' : 'Input Data Kuliah',
        text: isEn
            ? 'Drop in your deadlines and scattered lecture files.'
            : 'Masukin jadwal tugas dan materi yang numpuk di galeri.',
      ),
      (
        num: '3',
        title: isEn ? 'Enjoy Your Progress' : 'Nikmati Progresmu',
        text: isEn
            ? 'Keep everything tidy from your dashboard with total peace of mind!'
            : 'Pantau semua dari dashboard dan kelola kuliahmu dengan lebih tenang!',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final maxW = 1200.0;

          return Stack(
            children: [
              // Soft ambient corner tint matching Home.module.css blobs
              Positioned(
                top: -100,
                right: -90,
                child: IgnorePointer(
                  child: Container(
                    width: isWide ? 340 : 260,
                    height: isWide ? 340 : 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.blue100.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  // Sticky translucent top header matching Home.module.css
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.bg.withValues(alpha: 0.92),
                      border: const Border(
                        bottom: BorderSide(color: AppColors.line, width: 2),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxW),
                          child: SizedBox(
                            height: isWide ? 76 : 68,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isWide ? 24 : 14,
                              ),
                              child: Row(
                                children: [
                                  if (isWide) ...[
                                    const AppBrand(),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: () => _scrollTo(_featuresKey),
                                      child: Text(
                                        isEn ? 'Features' : 'Fitur',
                                        style: AppTextStyles.label.copyWith(
                                          color: AppColors.navy900,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    TextButton(
                                      onPressed: () => _scrollTo(_stepsKey),
                                      child: Text(
                                        isEn ? 'How It Works' : 'Cara Kerja',
                                        style: AppTextStyles.label.copyWith(
                                          color: AppColors.navy900,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                  ] else
                                    const Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: AppBrand(),
                                      ),
                                    ),
                                  TextButton(
                                    onPressed: () => _openAuth('login'),
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(44, 44),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                    ),
                                    child: Text(
                                      t.homeLoginBtn,
                                      style: AppTextStyles.label.copyWith(
                                        color: AppColors.navy900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  AppButton(
                                    variant: AppButtonVariant.accent,
                                    size: AppButtonSize.sm,
                                    onPressed: () => _openAuth('register'),
                                    child: Text(t.homeRegisterBtn),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollCtrl,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Hero Section
                          Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxW),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  isWide ? 24 : 20,
                                  isWide ? 64 : 28,
                                  isWide ? 24 : 20,
                                  isWide ? 96 : 44,
                                ),
                                child: isWide
                                    ? Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            flex: 12,
                                            child: _buildHeroContent(
                                              t,
                                              isWide: true,
                                            ),
                                          ),
                                          const SizedBox(width: 48),
                                          Expanded(
                                            flex: 10,
                                            child: _buildHeroGraphic(
                                              t,
                                              isWide: true,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        children: [
                                          _buildHeroGraphic(t, isWide: false),
                                          const SizedBox(height: 18),
                                          _buildHeroContent(t, isWide: false),
                                        ],
                                      ),
                              ),
                            ),
                          ),

                          // Features Section (white surface band)
                          Container(
                            key: _featuresKey,
                            padding: EdgeInsets.fromLTRB(
                              isWide ? 24 : 16,
                              isWide ? 72 : 48,
                              isWide ? 24 : 16,
                              isWide ? 80 : 52,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              border: Border.symmetric(
                                horizontal: BorderSide(
                                  color: AppColors.line,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: maxW),
                                child: Column(
                                  children: [
                                    Text(
                                      t.homeFeaturesTitle,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.displayMd.copyWith(
                                        fontSize: isWide ? 36 : null,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      t.homeFeaturesSubtitle,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.bodyMuted,
                                    ),
                                    SizedBox(height: isWide ? 40 : 28),
                                    if (isWide) ...[
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            flex: 7,
                                            child: _FeatureCard(
                                              tag: features[0].tag,
                                              title: features[0].title,
                                              text: features[0].text,
                                              bg: features[0].bg,
                                              accent: features[0].accent,
                                              iconBg: features[0].iconBg,
                                              tagBg: features[0].tagBg,
                                              tagFg: features[0].tagFg,
                                              icon: features[0].icon,
                                              expression:
                                                  features[0].expression,
                                              minHeight: 215,
                                            ),
                                          ),
                                          const SizedBox(width: 24),
                                          Expanded(
                                            flex: 5,
                                            child: _FeatureCard(
                                              tag: features[1].tag,
                                              title: features[1].title,
                                              text: features[1].text,
                                              bg: features[1].bg,
                                              accent: features[1].accent,
                                              iconBg: features[1].iconBg,
                                              tagBg: features[1].tagBg,
                                              tagFg: features[1].tagFg,
                                              icon: features[1].icon,
                                              expression:
                                                  features[1].expression,
                                              minHeight: 215,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            flex: 5,
                                            child: _FeatureCard(
                                              tag: features[2].tag,
                                              title: features[2].title,
                                              text: features[2].text,
                                              bg: features[2].bg,
                                              accent: features[2].accent,
                                              iconBg: features[2].iconBg,
                                              tagBg: features[2].tagBg,
                                              tagFg: features[2].tagFg,
                                              icon: features[2].icon,
                                              expression:
                                                  features[2].expression,
                                              minHeight: 215,
                                            ),
                                          ),
                                          const SizedBox(width: 24),
                                          Expanded(
                                            flex: 7,
                                            child: _FeatureCard(
                                              tag: features[3].tag,
                                              title: features[3].title,
                                              text: features[3].text,
                                              bg: features[3].bg,
                                              accent: features[3].accent,
                                              iconBg: features[3].iconBg,
                                              tagBg: features[3].tagBg,
                                              tagFg: features[3].tagFg,
                                              icon: features[3].icon,
                                              expression:
                                                  features[3].expression,
                                              minHeight: 215,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ] else
                                      for (final f in features) ...[
                                        _FeatureCard(
                                          tag: f.tag,
                                          title: f.title,
                                          text: f.text,
                                          bg: f.bg,
                                          accent: f.accent,
                                          iconBg: f.iconBg,
                                          tagBg: f.tagBg,
                                          tagFg: f.tagFg,
                                          icon: f.icon,
                                          expression: f.expression,
                                        ),
                                        const SizedBox(height: 16),
                                      ],
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Steps Section ("Gak Pakai Ribet")
                          Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxW),
                              child: Padding(
                                key: _stepsKey,
                                padding: EdgeInsets.fromLTRB(
                                  isWide ? 24 : 20,
                                  isWide ? 88 : 48,
                                  isWide ? 24 : 20,
                                  isWide ? 96 : 56,
                                ),
                                child: isWide
                                    ? Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: _buildStepsList(
                                              t,
                                              steps,
                                              isWide: true,
                                            ),
                                          ),
                                          const SizedBox(width: 48),
                                          const Expanded(
                                            child: Center(
                                              child: NotiMascot(
                                                size: 270,
                                                expression:
                                                    NotiExpression.senang,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        children: [
                                          const NotiMascot(
                                            size: 170,
                                            expression: NotiExpression.senang,
                                          ),
                                          const SizedBox(height: 16),
                                          _buildStepsList(
                                            t,
                                            steps,
                                            isWide: false,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),

                          const AppFooter(hasBottomNav: false),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Auth Drawer Overlay (?auth=login | ?auth=register)
              if (_authMode != null)
                AuthDrawerOverlay(
                  mode: _authMode!,
                  initialEmail: _registeredEmail,
                  initialSuccessMessage: _registerSuccess,
                  onClose: _closeAuth,
                  onSwitchMode: _switchAuthMode,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeroGraphic(AppStrings t, {required bool isWide}) {
    final notiSize = isWide ? 235.0 : 185.0;
    return SizedBox(
      height: isWide ? 280 : 210,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          NotiMascot(
            size: notiSize,
            expression: NotiExpression.semangat,
          ),
          Positioned(
            top: isWide ? 18 : 12,
            right: isWide ? 28 : 4,
            child: _FloatingHeroChip(
              icon: RemixIcons.checkDoubleLine,
              label: t.homeFloatDone,
              color: AppColors.mint500,
            ),
          ),
          Positioned(
            bottom: isWide ? 36 : 20,
            left: isWide ? 28 : 4,
            child: _FloatingHeroChip(
              icon: RemixIcons.filePdfFill,
              label: t.homeFloatFile,
              color: AppColors.blue600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroContent(AppStrings t, {required bool isWide}) {
    final align = isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final textAlign = isWide ? TextAlign.left : TextAlign.center;

    return Column(
      crossAxisAlignment: align,
      children: [
        const _PulsingHeroBadgeWrapper(),
        const SizedBox(height: 18),
        Text.rich(
          TextSpan(
            style: AppTextStyles.displayLg.copyWith(
              fontSize: isWide ? 54 : 34,
              height: 1.12,
            ),
            children: [
              TextSpan(text: '${t.homeHeroTitleBefore} '),
              TextSpan(
                text: t.homeHeroTitleHighlight,
                style: const TextStyle(color: AppColors.blue600),
              ),
              TextSpan(text: '\n${t.homeHeroTitleAfter}'),
            ],
          ),
          textAlign: textAlign,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            t.homeHeroSubtitle,
            textAlign: textAlign,
            style: AppTextStyles.bodyMuted.copyWith(
              fontSize: isWide ? 18 : 16,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 28),
        if (isWide)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 24,
            runSpacing: 12,
            children: [
              AppButton(
                size: AppButtonSize.lg,
                onPressed: () => _openAuth('register'),
                child: Text(t.homeHeroCta),
              ),
              TextButton(
                onPressed: () => _scrollTo(_featuresKey),
                child: Text(
                  t.homeHeroSecondary,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.navy900,
                    decoration: TextDecoration.underline,
                    decorationStyle: TextDecorationStyle.wavy,
                    decorationThickness: 2,
                  ),
                ),
              ),
            ],
          )
        else ...[
          AppButton(
            size: AppButtonSize.lg,
            fullWidth: true,
            onPressed: () => _openAuth('register'),
            child: Text(t.homeHeroCta),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => _scrollTo(_featuresKey),
            child: Text(
              t.homeHeroSecondary,
              style: AppTextStyles.label.copyWith(
                color: AppColors.navy900,
                decoration: TextDecoration.underline,
                decorationStyle: TextDecorationStyle.wavy,
                decorationThickness: 2,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStepsList(
    AppStrings t,
    List<({String num, String title, String text})> steps, {
    required bool isWide,
  }) {
    return Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          t.homeStepsTitle,
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: AppTextStyles.displayMd.copyWith(
            fontSize: isWide ? 36 : null,
          ),
        ),
        const SizedBox(height: 28),
        for (final step in steps) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.blue600,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.navy900,
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.navy900,
                      offset: Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  step.num,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.surface,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      step.text,
                      style: AppTextStyles.bodyMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class _PulsingHeroBadgeWrapper extends ConsumerStatefulWidget {
  const _PulsingHeroBadgeWrapper();

  @override
  ConsumerState<_PulsingHeroBadgeWrapper> createState() =>
      _PulsingHeroBadgeWrapperState();
}

class _PulsingHeroBadgeWrapperState
    extends ConsumerState<_PulsingHeroBadgeWrapper>
    with SingleTickerProviderStateMixin {
  AnimationController? _pulse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _pulse?.dispose();
      _pulse = null;
    } else {
      _pulse ??= AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: AppColors.line, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_pulse != null)
            AnimatedBuilder(
              animation: _pulse!,
              builder: (_, _) {
                final v = _pulse!.value;
                return Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.mint500,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mint500
                            .withValues(alpha: (1 - v) * 0.55),
                        spreadRadius: v * 5,
                        blurRadius: 0,
                      ),
                    ],
                  ),
                );
              },
            )
          else
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mint500,
              ),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              t.homeHeroBadge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.blue600,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingHeroChip extends StatelessWidget {
  const _FloatingHeroChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppCardPadding.none,
      customPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      borderRadius: AppRadius.mdAll,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.tag,
    required this.title,
    required this.text,
    required this.bg,
    required this.accent,
    required this.iconBg,
    required this.tagBg,
    required this.tagFg,
    required this.icon,
    required this.expression,
    this.minHeight,
  });

  final String tag;
  final String title;
  final String text;
  final Color bg;
  final Color accent;
  final Color iconBg;
  final Color tagBg;
  final Color tagFg;
  final IconData icon;
  final NotiExpression expression;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints:
          minHeight != null ? BoxConstraints(minHeight: minHeight!) : null,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.lineStrong, width: 2),
        boxShadow: AppShadows.card3d,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg - 2),
        child: Stack(
          children: [
            // Thick colored top stripe matching Home.module.css border-top: 6px
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(height: 6, color: accent),
            ),
            // Faint Noti watermark bottom-right
            Positioned(
              right: 8,
              bottom: 6,
              child: Opacity(
                opacity: 0.14,
                child: NotiMascot(
                  size: 56,
                  expression: expression,
                  interactive: false,
                  decorative: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.navy900,
                            width: 2,
                          ),
                        ),
                        child: Icon(icon, size: 24, color: tagFg),
                      ),
                      const Spacer(),
                      Transform.rotate(
                        angle: 2 * math.pi / 180,
                        child: AppBadge(
                          label: tag,
                          backgroundColor: tagBg,
                          textColor: tagFg,
                          borderColor: AppColors.navy900,
                          fontSize: 12,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(right: 28),
                    child: Text(
                      text,
                      style: AppTextStyles.bodyMuted.copyWith(fontSize: 14.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
