import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_brand.dart';
import '../../../../shared/widgets/app_button.dart';
import 'home_feature_card.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.t,
    required this.isWide,
    required this.maxWidth,
    required this.onFeaturesTap,
    required this.onStepsTap,
    required this.onLoginTap,
    required this.onRegisterTap,
  });

  final AppStrings t;
  final bool isWide;
  final double maxWidth;
  final VoidCallback onFeaturesTap;
  final VoidCallback onStepsTap;
  final VoidCallback onLoginTap;
  final VoidCallback onRegisterTap;

  @override
  Widget build(BuildContext context) {
    final stackMobileNav =
        !isWide &&
        maxWidth < 380 &&
        MediaQuery.textScalerOf(context).scale(1) > 1;
    final loginButton = TextButton(
      onPressed: onLoginTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(
        t.homeLoginBtn,
        style: AppTextStyles.label.copyWith(
          color: AppColors.navy900,
          fontSize: 15,
        ),
      ),
    );
    final registerButton = AppButton(
      variant: AppButtonVariant.accent,
      size: AppButtonSize.sm,
      onPressed: onRegisterTap,
      child: Text(t.homeRegisterBtn),
    );
    final mobileBrand = Expanded(
      child: Align(
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [const AppBrand()],
          ),
        ),
      ),
    );

    return Container(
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
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SizedBox(
              height: isWide
                  ? 76
                  : stackMobileNav
                  ? 148
                  : 68,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 14),
                child: stackMobileNav
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(children: [mobileBrand]),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.end,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 4,
                            children: [loginButton, registerButton],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          if (isWide) ...[
                            const AppBrand(),
                            const Spacer(),
                            TextButton(
                              onPressed: onFeaturesTap,
                              child: Text(
                                t.homeNavFeatures,
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.navy900,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            TextButton(
                              onPressed: onStepsTap,
                              child: Text(
                                t.homeNavSteps,
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.navy900,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const Spacer(),
                          ] else
                            mobileBrand,
                          if (!isWide) const SizedBox(width: 16),
                          loginButton,
                          const SizedBox(width: 12),
                          registerButton,
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeFeaturesBand extends StatelessWidget {
  const HomeFeaturesBand({
    super.key,
    required this.t,
    required this.features,
    required this.scrollController,
    required this.isWide,
    required this.maxWidth,
  });

  final AppStrings t;
  final List<HomeFeatureData> features;
  final ScrollController scrollController;
  final bool isWide;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isWide ? 24 : 16,
        isWide ? 72 : 48,
        isWide ? 24 : 16,
        isWide ? 80 : 52,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.line, width: 2),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            children: [
              FeatureScrollReveal(
                scrollController: scrollController,
                translateOnReveal: true,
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
                  ],
                ),
              ),
              SizedBox(height: isWide ? 40 : 28),
              if (isWide) ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 7,
                        child: FeatureScrollReveal(
                          scrollController: scrollController,
                          child: HomeFeatureCard(
                            feature: features[0],
                            minHeight: 215,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 5,
                        child: FeatureScrollReveal(
                          scrollController: scrollController,
                          child: HomeFeatureCard(
                            feature: features[1],
                            minHeight: 215,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: FeatureScrollReveal(
                          scrollController: scrollController,
                          child: HomeFeatureCard(
                            feature: features[2],
                            minHeight: 215,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 7,
                        child: FeatureScrollReveal(
                          scrollController: scrollController,
                          child: HomeFeatureCard(
                            feature: features[3],
                            minHeight: 215,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 340) {
                      return Column(
                        children: [
                          for (final f in features) ...[
                            FeatureScrollReveal(
                              scrollController: scrollController,
                              child: HomeFeatureCard(feature: f),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      );
                    }
                    const gap = 12.0;
                    final cardWidth = (constraints.maxWidth - gap) / 2;
                    return Column(
                      children: [
                        for (int i = 0; i < features.length; i += 2) ...[
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  width: cardWidth,
                                  child: FeatureScrollReveal(
                                    scrollController: scrollController,
                                    child: HomeFeatureCard(
                                      feature: features[i],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: gap),
                                SizedBox(
                                  width: cardWidth,
                                  child: i + 1 < features.length
                                      ? FeatureScrollReveal(
                                          scrollController: scrollController,
                                          child: HomeFeatureCard(
                                            feature: features[i + 1],
                                          ),
                                        )
                                      : const SizedBox(),
                                ),
                              ],
                            ),
                          ),
                          if (i + 2 < features.length)
                            const SizedBox(height: gap),
                        ],
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
