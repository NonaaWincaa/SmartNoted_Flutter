import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/noti_mascot.dart';

class DashboardPanel extends StatelessWidget {
  const DashboardPanel({
    super.key,
    required this.headerColor,
    required this.headerFg,
    required this.icon,
    required this.title,
    required this.statValue,
    required this.statUnit,
    required this.body,
    required this.footerLabel,
    required this.onFooterTap,
    this.stretch = false,
  });

  final Color headerColor;
  final Color headerFg;
  final IconData icon;
  final String title;
  final String statValue;
  final String statUnit;
  final Widget body;
  final String footerLabel;
  final VoidCallback onFooterTap;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final bodyContainer = Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(20),
      child: body,
    );

    return AppCard(
      padding: AppCardPadding.none,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md - 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: stretch ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: headerColor,
                border: const Border(
                  bottom: BorderSide(color: AppColors.navy900, width: 2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 22, color: headerFg),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.cardTitle.copyWith(
                            color: headerFg,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        statValue,
                        style: AppTextStyles.displayMd.copyWith(
                          color: headerFg,
                          fontSize: 32,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        statUnit,
                        style: AppTextStyles.label.copyWith(
                          color: headerFg.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (stretch) Expanded(child: bodyContainer) else bodyContainer,
            InkWell(
              onTap: onFooterTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: const BoxDecoration(
                  color: AppColors.bg,
                  border: Border(
                    top: BorderSide(color: AppColors.line, width: 2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      footerLabel,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.blue600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      RemixIcons.arrowRightLine,
                      size: 16,
                      color: AppColors.blue600,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PanelErrorBody extends StatelessWidget {
  const PanelErrorBody({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          const Icon(
            RemixIcons.errorWarningLine,
            size: 28,
            color: AppColors.coral500,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.small.copyWith(color: AppColors.coralNotifInk),
          ),
          const SizedBox(height: 10),
          AppButton(
            size: AppButtonSize.sm,
            variant: AppButtonVariant.secondary,
            onPressed: onRetry,
            child: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}

class DashboardFileRow extends StatelessWidget {
  const DashboardFileRow({super.key, required this.file});

  final Map<String, dynamic> file;

  @override
  Widget build(BuildContext context) {
    final title = file['title']?.toString() ?? 'File';
    final rawType = file['type']?.toString().trim().toUpperCase() ?? '';
    final ext = rawType.isNotEmpty && rawType != 'FILES' && rawType != 'ALL'
        ? rawType
        : (title.contains('.')
            ? title.split('.').last.trim().toUpperCase()
            : 'FILE');
    final sizeLabel = file['size_label']?.toString() ?? '';

    final (Color bg, Color fg) = switch (ext) {
      'PDF' => (AppColors.filePdfBg, AppColors.filePdfFg),
      'DOC' || 'DOCX' => (AppColors.fileDocBg, AppColors.fileDocFg),
      'JPG' || 'JPEG' || 'PNG' || 'WEBP' || 'SVG' => (
          AppColors.fileMediaBg,
          AppColors.fileMediaFg,
        ),
      'XLS' || 'XLSX' || 'CSV' => (
          AppColors.fileSheetBg,
          AppColors.fileSheetFg,
        ),
      _ => (AppColors.bg, AppColors.muted),
    };

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(RemixIcons.fileLine, size: 20, color: fg),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      ext,
                      style: AppTextStyles.caption.copyWith(
                        color: fg,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (sizeLabel.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(sizeLabel, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SummaryPlaceholderRow extends StatelessWidget {
  const SummaryPlaceholderRow({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.label.copyWith(fontSize: 14.5)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTextStyles.caption),
            ],
          ),
        ),
      ],
    );
  }
}

class EmptyPanelBody extends StatelessWidget {
  const EmptyPanelBody({
    super.key,
    required this.expression,
    required this.text,
  });

  final NotiExpression expression;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Opacity(
            opacity: 0.6,
            child: NotiMascot(
              size: 80,
              expression: expression,
              decorative: true,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.small.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
