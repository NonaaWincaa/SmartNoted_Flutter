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
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/loading_spinner.dart';
import '../../../shared/widgets/noti_mascot.dart';
import '../../../shared/widgets/page_background.dart';
import '../../../shared/widgets/toast.dart';

/// Temporary Stage 1 foundation preview verifying bundled fonts, RemixIcon
/// glyphs, hard-shadow 3D buttons/cards, Noti expressions, dialogs, toasts,
/// language toggle, and placeholder routes. Replaced by real screens in
/// Stage 2 & Stage 3.
class Stage1PreviewPage extends ConsumerWidget {
  const Stage1PreviewPage({
    super.key,
    this.stageLabel = 'Fondasi Tahap 1',
    this.pageKey = PageThemeKey.dashboard,
    this.authModeHint,
  });

  final String stageLabel;
  final PageThemeKey pageKey;
  final String? authModeHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final t = AppStrings.of(lang);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PageBackground(
        page: pageKey,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Minimal top bar preview
                AppCard(
                  padding: AppCardPadding.sm,
                  child: Row(
                    children: [
                      const Expanded(child: AppBrand()),
                      AppButton(
                        variant: AppButtonVariant.secondary,
                        size: AppButtonSize.sm,
                        pill: true,
                        icon: RemixIcons.translate2,
                        onPressed: () =>
                            ref.read(languageProvider.notifier).toggle(),
                        child: Text(lang.shortCode),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Hero summary card
                AppCard(
                  borderColor: AppColors.lineStrong,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppBadge(
                        label: stageLabel,
                        dotColor: AppColors.mint500,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        authModeHint != null
                            ? '$stageLabel (?auth=$authModeHint)'
                            : t.homeHeroTitleBefore,
                        style: AppTextStyles.displayMd,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t.homeHeroSubtitle,
                        style: AppTextStyles.bodyMuted,
                      ),
                      const SizedBox(height: 16),
                      // All 4 Noti expressions
                      const Wrap(
                        alignment: WrapAlignment.spaceAround,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _NotiChip(
                            label: 'senang',
                            expression: NotiExpression.senang,
                          ),
                          _NotiChip(
                            label: 'semangat',
                            expression: NotiExpression.semangat,
                          ),
                          _NotiChip(
                            label: 'bingung',
                            expression: NotiExpression.bingung,
                          ),
                          _NotiChip(
                            label: 'tidur',
                            expression: NotiExpression.tidur,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Buttons showcase
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AppButton (3D)', style: AppTextStyles.cardTitle),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 12,
                        children: [
                          AppButton(
                            onPressed: () => ref
                                .read(toastProvider.notifier)
                                .success('Toast sukses aktif!'),
                            child: const Text('Primary'),
                          ),
                          AppButton(
                            variant: AppButtonVariant.accent,
                            pill: true,
                            onPressed: () => ref
                                .read(toastProvider.notifier)
                                .info('Toast info aktif!'),
                            child: const Text('Accent Pill'),
                          ),
                          AppButton(
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.sm,
                            icon: RemixIcons.calendarEventLine,
                            onPressed: () => context.go(AppRoutes.calendar),
                            child: Text(t.navCalendar),
                          ),
                          AppButton(
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.sm,
                            icon: RemixIcons.teamLine,
                            onPressed: () => context.go(AppRoutes.collaboration),
                            child: Text(t.navCollaboration),
                          ),
                          AppButton(
                            variant: AppButtonVariant.danger,
                            size: AppButtonSize.sm,
                            icon: RemixIcons.deleteBin6Line,
                            onPressed: () async {
                              final ok = await ConfirmDialog.show(context);
                              if (ok && context.mounted) {
                                ref
                                    .read(toastProvider.notifier)
                                    .error('Aksi dikonfirmasi (demo).');
                              }
                            },
                            child: Text(t.delete),
                          ),
                          const AppButton(
                            onPressed: null,
                            child: Text('Disabled'),
                          ),
                          const AppButton(
                            loading: true,
                            onPressed: null,
                            child: Text('Loading'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Input & states showcase
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Input & States', style: AppTextStyles.cardTitle),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: t.emailLabel,
                        hintText: t.emailPlaceholder,
                        prefixIcon: RemixIcons.mailLine,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: t.passwordLabel,
                        hintText: t.loginPasswordPlaceholder,
                        helperText: t.passwordHint,
                        prefixIcon: RemixIcons.lock2Line,
                        isPassword: true,
                      ),
                      const SizedBox(height: 12),
                      const LoadingSpinner(),
                      const SizedBox(height: 8),
                      EmptyState(
                        title: t.emptyDefaultTitle,
                        description: t.calendarPlaceholderDesc,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotiChip extends StatelessWidget {
  const _NotiChip({required this.label, required this.expression});

  final String label;
  final NotiExpression expression;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NotiMascot(expression: expression, size: 70),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}
