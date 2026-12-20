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
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../../shared/widgets/page_background.dart';

/// Placeholder page for `/calendar` and `/collaboration` while those modules
/// are built by another team member. Displays a sleeping Noti mascot and the
/// "Segera hadir" message per specification.
class ComingSoonPage extends ConsumerWidget {
  const ComingSoonPage({
    super.key,
    required this.pageKey,
    required this.title,
    required this.description,
    required this.icon,
  });

  final PageThemeKey pageKey;
  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final palette = PagePalette.forKey(pageKey);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PageBackground(
        page: pageKey,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AppCard(
                  borderColor: palette.accent.withValues(alpha: 0.45),
                  shadowColor: palette.accent.withValues(alpha: 0.25),
                  padding: AppCardPadding.lg,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppBadge(
                        label: t.comingSoon,
                        icon: icon,
                        backgroundColor: palette.accentSoft,
                        textColor: AppColors.navy900,
                        borderColor: palette.accent,
                      ),
                      const SizedBox(height: 16),
                      const NotiMascot(
                        expression: NotiExpression.tidur,
                        size: 132,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.displaySm,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMuted,
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        icon: RemixIcons.dashboardLine,
                        pill: true,
                        onPressed: () => context.go(AppRoutes.dashboard),
                        child: Text(t.backToDashboard),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
