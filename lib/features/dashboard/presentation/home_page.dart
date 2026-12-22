import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../shared/widgets/app_footer.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../auth/presentation/auth_drawer.dart';
import 'widgets/home_feature_card.dart';
import 'widgets/home_hero.dart';
import 'widgets/home_sections.dart';
import 'widgets/home_steps_section.dart';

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

    final features = [
      HomeFeatureData(
        tag: t.homeFeature1Tag,
        title: t.homeFeature1Title,
        text: t.homeFeature1Text,
        bg: AppColors.featureBlueBg,
        accent: AppColors.blue600,
        iconBg: AppColors.blue100,
        tagBg: AppColors.blue100,
        tagFg: AppColors.blue600,
        icon: RemixIcons.calendarTodoLine,
        expression: NotiExpression.semangat,
        floatDelaySec: 0.0,
        notiDelaySec: -0.5,
      ),
      HomeFeatureData(
        tag: t.homeFeature2Tag,
        title: t.homeFeature2Title,
        text: t.homeFeature2Text,
        bg: AppColors.featureYellowBg,
        accent: AppColors.sun400,
        iconBg: AppColors.featureYellowIconBg,
        tagBg: AppColors.sunTint,
        tagFg: AppColors.amberNotifInk,
        icon: RemixIcons.cloudLine,
        expression: NotiExpression.senang,
        floatDelaySec: -2.0,
        notiDelaySec: -2.0,
      ),
      HomeFeatureData(
        tag: t.homeFeature3Tag,
        title: t.homeFeature3Title,
        text: t.homeFeature3Text,
        bg: AppColors.featureMintBg,
        accent: AppColors.mint500,
        iconBg: AppColors.featureMintIconBg,
        tagBg: AppColors.featureMintTagBg,
        tagFg: AppColors.featureMintTagFg,
        icon: RemixIcons.groupLine,
        expression: NotiExpression.semangat,
        floatDelaySec: -1.0,
        notiDelaySec: -3.5,
      ),
      HomeFeatureData(
        tag: t.homeFeature4Tag,
        title: t.homeFeature4Title,
        text: t.homeFeature4Text,
        bg: AppColors.featureVioletBg,
        accent: AppColors.violet500,
        iconBg: AppColors.featureVioletIconBg,
        tagBg: AppColors.featureVioletTagBg,
        tagFg: AppColors.featureVioletTagFg,
        icon: RemixIcons.bookOpenLine,
        expression: NotiExpression.senang,
        floatDelaySec: -3.0,
        notiDelaySec: -5.0,
      ),
    ];

    final steps = [
      HomeStepData(num: '1', title: t.homeStep1Title, text: t.homeStep1Text),
      HomeStepData(num: '2', title: t.homeStep2Title, text: t.homeStep2Text),
      HomeStepData(num: '3', title: t.homeStep3Title, text: t.homeStep3Text),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final isMobile = constraints.maxWidth < 600;
          const maxW = 1200.0;

          return Stack(
            children: [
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
                  HomeTopBar(
                    t: t,
                    isWide: isWide,
                    maxWidth: maxW,
                    onFeaturesTap: () => _scrollTo(_featuresKey),
                    onStepsTap: () => _scrollTo(_stepsKey),
                    onLoginTap: () => _openAuth('login'),
                    onRegisterTap: () => _openAuth('register'),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollCtrl,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: maxW),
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
                                            child: HomeHeroContent(
                                              t: t,
                                              isWide: true,
                                              onGetStarted: () =>
                                                  _openAuth('register'),
                                              onSeeFeatures: () =>
                                                  _scrollTo(_featuresKey),
                                            ),
                                          ),
                                          const SizedBox(width: 48),
                                          Expanded(
                                            flex: 10,
                                            child: HomeHeroGraphic(
                                              t: t,
                                              isWide: true,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        children: isMobile
                                            ? [
                                                HomeHeroGraphic(
                                                  t: t,
                                                  isWide: false,
                                                ),
                                                const SizedBox(height: 16),
                                                HomeHeroContent(
                                                  t: t,
                                                  isWide: false,
                                                  onGetStarted: () =>
                                                      _openAuth('register'),
                                                  onSeeFeatures: () =>
                                                      _scrollTo(_featuresKey),
                                                ),
                                              ]
                                            : [
                                                HomeHeroContent(
                                                  t: t,
                                                  isWide: false,
                                                  onGetStarted: () =>
                                                      _openAuth('register'),
                                                  onSeeFeatures: () =>
                                                      _scrollTo(_featuresKey),
                                                ),
                                                const SizedBox(height: 24),
                                                HomeHeroGraphic(
                                                  t: t,
                                                  isWide: false,
                                                ),
                                              ],
                                      ),
                              ),
                            ),
                          ),
                          HomeFeaturesBand(
                            key: _featuresKey,
                            t: t,
                            features: features,
                            scrollController: _scrollCtrl,
                            isWide: isWide,
                            maxWidth: maxW,
                          ),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: maxW),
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
                                            child: HomeStepsList(
                                              t: t,
                                              steps: steps,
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
                                          HomeStepsList(
                                            t: t,
                                            steps: steps,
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
}
