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
              height: isWide ? 76 : 68,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 14),
                child: Row(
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
                      const Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: AppBrand(),
                        ),
                      ),
                    TextButton(
                      onPressed: onLoginTap,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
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
                      onPressed: onRegisterTap,
                      child: Text(t.homeRegisterBtn),
                    ),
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
                Row(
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
                const SizedBox(height: 24),
                Row(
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
              ] else
                for (final f in features) ...[
                  FeatureScrollReveal(
                    scrollController: scrollController,
                    child: HomeFeatureCard(feature: f),
                  ),
                  const SizedBox(height: 16),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
