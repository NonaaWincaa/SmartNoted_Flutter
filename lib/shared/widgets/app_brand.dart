import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Exact Flutter port of `frontend/src/components/Brand.jsx`.
/// Renders the 32x32 rounded square notebook mark with 3 horizontal white bars
/// beside the "Smart Noted" wordmark.
class AppBrand extends StatelessWidget {
  const AppBrand({super.key, this.dark = false, this.onTap});

  final bool dark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = dark ? AppColors.surface : AppColors.navy900;
    final markBg = dark ? Colors.transparent : AppColors.blue600;
    final markBorder = dark
        ? Border.all(color: AppColors.surface, width: 2)
        : null;
    final horizontalPad = dark ? 5.0 : 7.0;

    final content = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            padding: EdgeInsets.symmetric(horizontal: horizontalPad),
            decoration: BoxDecoration(
              color: markBg,
              borderRadius: BorderRadius.circular(8),
              border: markBorder,
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BrandBar(widthFactor: 1.0),
                SizedBox(height: 4),
                _BrandBar(widthFactor: 0.75),
                SizedBox(height: 4),
                _BrandBar(widthFactor: 0.55),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Smart Noted',
                maxLines: 1,
                style: AppTextStyles.brandWordmark.copyWith(
                  color: textColor,
                  fontSize: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: content,
      ),
    );
  }
}

class _BrandBar extends StatelessWidget {
  const _BrandBar({required this.widthFactor});

  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 2,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
