import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_language.dart';
import '../../core/l10n/app_translations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_brand.dart';

/// Exact Flutter port of `frontend/src/components/Footer.jsx` and
/// `Footer.module.css`:
/// - `#0F1E5C` background with `4px` `#1D4ED8` top border
/// - Brand mark (dark variant), tagline, Android & iPhone "Segera hadir" badges
/// - Contact email/phone rows with circular glass icons
/// - 6 social icon circles (Instagram, Facebook, X, YouTube, LinkedIn, TikTok)
/// - Responsive: 1 column on mobile, 2 columns on tablet/desktop (`>= 768px`).
class AppFooter extends ConsumerWidget {
  const AppFooter({super.key, this.hasBottomNav = false, this.onBrandTap});

  final bool hasBottomNav;
  final VoidCallback? onBrandTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final bottomInset = hasBottomNav
        ? 0.0
        : MediaQuery.paddingOf(context).bottom;

    final brandCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBrand(dark: true, onTap: onBrandTap),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Text(
            t.footerDesc,
            style: AppTextStyles.body.copyWith(
              color: AppColors.blue100,
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          t.footerMobileAppHeading,
          style: AppTextStyles.cardTitle.copyWith(
            color: AppColors.surface,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _AppStorePill(
              icon: RemixIcons.androidLine,
              label: t.footerComingSoonOn,
              platform: 'Android',
            ),
            _AppStorePill(
              icon: RemixIcons.appleLine,
              label: t.footerComingSoonOn,
              platform: 'iPhone',
            ),
          ],
        ),
      ],
    );

    final infoCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.footerContactHeading,
          style: AppTextStyles.cardTitle.copyWith(
            color: AppColors.surface,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 12),
        const _ContactRow(
          icon: RemixIcons.mailLine,
          text: 'halo@smartnoted.id',
        ),
        const SizedBox(height: 10),
        const _ContactRow(icon: RemixIcons.phoneLine, text: '0851-9921-3852'),
        const SizedBox(height: 26),
        Text(
          t.footerFollowHeading,
          style: AppTextStyles.cardTitle.copyWith(
            color: AppColors.surface,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 12),
        const Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _SocialCircle(icon: RemixIcons.instagramLine, tooltip: 'Instagram'),
            _SocialCircle(icon: RemixIcons.facebookFill, tooltip: 'Facebook'),
            _SocialCircle(icon: RemixIcons.twitterXFill, tooltip: 'X'),
            _SocialCircle(icon: RemixIcons.youtubeFill, tooltip: 'YouTube'),
            _SocialCircle(icon: RemixIcons.linkedinFill, tooltip: 'LinkedIn'),
            _SocialCircle(icon: RemixIcons.tiktokFill, tooltip: 'TikTok'),
          ],
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.navy900,
            border: Border(top: BorderSide(color: AppColors.blue600, width: 4)),
          ),
          padding: EdgeInsets.fromLTRB(
            isWide ? 24 : 20,
            44,
            isWide ? 24 : 20,
            28 + bottomInset,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: brandCol),
                        const SizedBox(width: 48),
                        Expanded(flex: 5, child: infoCol),
                      ],
                    )
                  else ...[
                    brandCol,
                    const SizedBox(height: 30),
                    infoCol,
                  ],
                  const SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 20),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: AppColors.footerDivider,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Text(
                      '© 2026 Smart Noted',
                      style: AppTextStyles.small.copyWith(
                        color: AppColors.blue100,
                        fontSize: 14,
                      ),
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

class _AppStorePill extends StatelessWidget {
  const _AppStorePill({
    required this.icon,
    required this.label,
    required this.platform,
  });

  final IconData icon;
  final String label;
  final String platform;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.navyDeep,
        borderRadius: AppRadius.pillAll,
        border: Border.all(
          color: AppColors.surface.withValues(alpha: 0.28),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.footerBadgeBg,
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: AppColors.surface),
            const SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.blue100,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
                Text(
                  platform,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.surface,
                    fontSize: 15,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.footerCircleBg,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.footerCircleBorder, width: 1),
          ),
          child: Icon(icon, size: 17, color: AppColors.surface),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(
              color: AppColors.blue100,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

class _SocialCircle extends StatelessWidget {
  const _SocialCircle({required this.icon, required this.tooltip});

  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.footerCircleBg,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.footerCircleBorder, width: 1),
        ),
        child: Icon(icon, size: 20, color: AppColors.surface),
      ),
    );
  }
}
