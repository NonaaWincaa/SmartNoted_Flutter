import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/noti_mascot.dart';

class HomeHeroGraphic extends StatelessWidget {
  const HomeHeroGraphic({
    super.key,
    required this.t,
    required this.isWide,
  });

  final AppStrings t;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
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
            child: FloatingHeroChip(
              icon: RemixIcons.checkDoubleLine,
              label: t.homeFloatDone,
              color: AppColors.mint500,
            ),
          ),
          Positioned(
            bottom: isWide ? 36 : 20,
            left: isWide ? 28 : 4,
            child: FloatingHeroChip(
              icon: RemixIcons.filePdfFill,
              label: t.homeFloatFile,
              color: AppColors.blue600,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeHeroContent extends StatelessWidget {
  const HomeHeroContent({
    super.key,
    required this.t,
    required this.isWide,
    required this.onGetStarted,
    required this.onSeeFeatures,
  });

  final AppStrings t;
  final bool isWide;
  final VoidCallback onGetStarted;
  final VoidCallback onSeeFeatures;

  @override
  Widget build(BuildContext context) {
    final align = isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final textAlign = isWide ? TextAlign.left : TextAlign.center;

    return Column(
      crossAxisAlignment: align,
      children: [
        const PulsingHeroBadge(),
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
                onPressed: onGetStarted,
                child: Text(t.homeHeroCta),
              ),
              TextButton(
                onPressed: onSeeFeatures,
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
            onPressed: onGetStarted,
            child: Text(t.homeHeroCta),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: onSeeFeatures,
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
}

class PulsingHeroBadge extends ConsumerStatefulWidget {
  const PulsingHeroBadge({super.key});

  @override
  ConsumerState<PulsingHeroBadge> createState() => _PulsingHeroBadgeState();
}

class _PulsingHeroBadgeState extends ConsumerState<PulsingHeroBadge>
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

class FloatingHeroChip extends StatelessWidget {
  const FloatingHeroChip({
    super.key,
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
