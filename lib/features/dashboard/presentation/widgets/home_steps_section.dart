import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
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
      crossAxisAlignment: isWide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          t.homeStepsTitle,
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: AppTextStyles.displayMd.copyWith(fontSize: isWide ? 36 : null),
        ),
        const SizedBox(height: 28),
        if (isWide)
          for (final step in steps) ...[
            _HomeStepRow(step: step),
            const SizedBox(height: 20),
          ]
        else
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 600) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int i = 0; i < steps.length; i++) ...[
                        Expanded(
                          child: _CompactStepCard(step: steps[i], wide: true),
                        ),
                        if (i < steps.length - 1) const SizedBox(width: 12),
                      ],
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _CompactStepCard(step: steps[0], wide: false),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _CompactStepCard(step: steps[1], wide: false),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _CompactStepCard(step: steps[2], wide: true),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _CompactStepCard extends StatelessWidget {
  const _CompactStepCard({required this.step, required this.wide});

  final HomeStepData step;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final number = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.blue600,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.navy900, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.navy900,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        step.num,
        style: AppTextStyles.cardTitle.copyWith(
          color: AppColors.surface,
          fontSize: 15,
        ),
      ),
    );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          step.title,
          style: AppTextStyles.cardTitle.copyWith(fontSize: wide ? 15 : 14),
        ),
        const SizedBox(height: 3),
        Text(step.text, style: AppTextStyles.caption.copyWith(height: 1.35)),
      ],
    );

    return Container(
      constraints: BoxConstraints(minHeight: wide ? 92 : 128),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.lineStrong, width: 2),
      ),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                number,
                const SizedBox(width: 10),
                Expanded(child: copy),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [number, const SizedBox(height: 8), copy],
            ),
    );
  }
}

class _HomeStepRow extends StatelessWidget {
  const _HomeStepRow({required this.step});

  final HomeStepData step;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.blue600,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.navy900, width: 2),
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
              Text(step.text, style: AppTextStyles.bodyMuted),
            ],
          ),
        ),
      ],
    );
  }
}
