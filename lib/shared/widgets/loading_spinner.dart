import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_language.dart';
import '../../core/l10n/app_translations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

/// Port of `frontend/src/components/LoadingSpinner.jsx`.
class LoadingSpinner extends ConsumerWidget {
  const LoadingSpinner({
    super.key,
    this.text,
    this.fullPage = false,
    this.size = 32,
  });

  final String? text;
  final bool fullPage;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final palette = context.pagePalette;
    final resolvedText = text ?? t.loading;

    final indicator = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        backgroundColor: AppColors.navy900.withValues(alpha: 0.12),
        valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
      ),
    );

    if (fullPage) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              indicator,
              if (resolvedText.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  resolvedText,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.small.copyWith(
                    color: AppColors.muted,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          if (resolvedText.isNotEmpty) ...[
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                resolvedText,
                style: AppTextStyles.small.copyWith(
                  color: AppColors.muted,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
