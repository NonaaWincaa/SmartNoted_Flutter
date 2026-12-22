import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../admin_shared.dart';

class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.gradient,
    required this.metaText,
    this.chip,
  });

  final String label;
  final String value;
  final IconData icon;
  final List<Color> gradient;
  final String metaText;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final chipWidget = chip;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final headerHeight = 128 + (textScale - 1).clamp(0.0, 1.0).toDouble() * 48;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.line, width: 2),
        boxShadow: AppShadows.card3d,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: headerHeight,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 2,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.surface.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, size: 15, color: AppColors.surface),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: AppTextStyles.displayMd.copyWith(
                        color: AppColors.surface,
                        fontSize: 26,
                        height: 1.05,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: chipWidget == null
                  ? Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        metaText,
                        maxLines: 2,
                        style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        chipWidget,
                        Text(
                          metaText,
                          maxLines: 2,
                          style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class AttentionRow extends StatelessWidget {
  const AttentionRow({super.key, required this.item, required this.onAction});

  final Map<String, dynamic> item;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final isImportant = item['severity']?.toString() == 'important';
    final badgeLabel = item['badge_label']?.toString() ?? 'Info';
    final title = item['title']?.toString() ?? '';
    final actionLabel = item['action_label']?.toString() ?? 'Lihat';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.systemSoft,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              isImportant
                  ? AdminPill.warning(badgeLabel)
                  : AdminPill.info(badgeLabel),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: AppTextStyles.label.copyWith(fontSize: 13.5),
                ),
              ),
            ],
          ),
          AppButton(
            size: AppButtonSize.sm,
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class FeatureSparkRow extends StatelessWidget {
  const FeatureSparkRow({
    super.key,
    required this.feature,
    required this.formattedCount,
    required this.unit,
  });

  final Map<String, dynamic> feature;
  final String formattedCount;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final key = feature['key']?.toString() ?? '';
    final label = feature['label']?.toString() ?? key;
    final series = (feature['daily_series'] as List<dynamic>? ?? const [])
        .map((e) => (e as num?)?.toInt() ?? 0)
        .toList();
    final maxVal = series.fold<int>(1, (a, b) => b > a ? b : a);

    final (IconData icon, Color bg, Color fg) = switch (key) {
      'cloud' => (
        Icons.cloud_outlined,
        AppColors.amberNotifSoft,
        AppColors.sun400,
      ),
      'kolaborasi' => (
        Icons.chat_bubble_outline,
        AppColors.mintNotifSoft,
        AppColors.mint500,
      ),
      _ => (
        Icons.calendar_today_outlined,
        AppColors.blue100,
        AppColors.blue600,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.systemSoft,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.line, width: 1),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.label.copyWith(fontSize: 14)),
                Text('$formattedCount $unit', style: AppTextStyles.caption),
              ],
            ),
          ),
          SizedBox(
            height: 30,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final v in series) ...[
                  Container(
                    width: 8,
                    height: v == 0 ? 4 : (v / maxVal * 26).clamp(6.0, 26.0),
                    decoration: BoxDecoration(
                      color: v == 0 ? AppColors.line : fg,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 3),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
