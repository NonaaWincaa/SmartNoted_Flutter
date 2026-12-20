import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class HomeStepData {
  const HomeStepData({
    required this.num,
    required this.title,
    required this.text,
  });

  final String num;
  final String title;
  final String text;
}

class HomeStepsList extends StatelessWidget {
  const HomeStepsList({
    super.key,
    required this.t,
    required this.steps,
    required this.isWide,
  });

  final AppStrings t;
  final List<HomeStepData> steps;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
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
