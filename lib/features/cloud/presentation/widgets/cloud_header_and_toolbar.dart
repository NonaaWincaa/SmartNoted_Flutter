import 'package:flutter/material.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/cloud_file_model.dart';

class CloudHeaderBanner extends StatelessWidget {
  const CloudHeaderBanner({
    super.key,
    required this.t,
    required this.isWide,
    required this.usedBytes,
    required this.quotaBytes,
  });

  final AppStrings t;
  final bool isWide;
  final int usedBytes;
  final int quotaBytes;

  @override
  Widget build(BuildContext context) {
    final usedPct =
        quotaBytes > 0 ? (usedBytes / quotaBytes).clamp(0.0, 1.0) : 0.0;
    final pctInt = (usedPct * 100).round();
    final quotaHint = pctInt > 90
        ? t.cloudQuotaCritical
        : pctInt > 80
            ? t.cloudQuotaWarm
            : t.cloudQuotaPlenty;

    final headerText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBadge(
          label: t.cloudBadge,
          icon: RemixIcons.cloudLine,
          backgroundColor: AppColors.surface,
          textColor: AppColors.navy900,
          borderColor: AppColors.sun400,
        ),
        const SizedBox(height: 10),
        Text(
          t.cloudTitle,
          style: AppTextStyles.displayMd.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 4),
        Text(t.cloudSubtitle, style: AppTextStyles.bodyMuted),
      ],
    );

    final quotaCard = AppCard(
      padding: AppCardPadding.md,
      borderColor: AppColors.lineStrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  t.cloudStorageUsed,
                  style: AppTextStyles.small.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${CloudFileModel.formatBytes(usedBytes, isEn: t.isEn)} / ${CloudFileModel.formatBytes(quotaBytes, isEn: t.isEn)}',
                  textAlign: TextAlign.end,
                  style: AppTextStyles.label.copyWith(fontSize: 13.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: AppRadius.pillAll,
            child: Container(
              height: 10,
              color: AppColors.blue100,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor:
                      usedPct < 0.01 && usedBytes > 0 ? 0.015 : usedPct,
                  child: Container(
                    decoration: BoxDecoration(
                      color:
                          pctInt > 90 ? AppColors.coral500 : AppColors.blue600,
                      borderRadius: AppRadius.pillAll,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(quotaHint, style: AppTextStyles.caption),
        ],
      ),
    );

    return Container(
      padding: EdgeInsets.all(isWide ? 26 : 18),
      decoration: BoxDecoration(
        color: AppColors.sunSoft,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.sun400, width: 2),
        boxShadow: AppShadows.card3d,
      ),
      child: isWide
          ? Row(
              children: [
                Expanded(flex: 6, child: headerText),
                const SizedBox(width: 24),
                Expanded(flex: 4, child: quotaCard),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headerText,
                const SizedBox(height: 16),
                quotaCard,
              ],
            ),
    );
  }
}

class CloudUploadCard extends StatelessWidget {
  const CloudUploadCard({
    super.key,
    required this.t,
    required this.isWide,
    required this.uploading,
    required this.onPick,
  });

  final AppStrings t;
  final bool isWide;
  final bool uploading;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final icon = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.blue100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blue500, width: 1.5),
      ),
      child: Icon(
        uploading ? RemixIcons.loader4Line : RemixIcons.uploadCloud2Line,
        size: 24,
        color: AppColors.blue600,
      ),
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          uploading ? t.cloudUploadTitleBusy : t.cloudUploadTitleIdle,
          style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 2),
        Text(
          t.cloudUploadHint(ApiConstants.maxUploadSizeMb),
          style: AppTextStyles.caption,
        ),
      ],
    );

    final button = AppButton(
      variant: AppButtonVariant.accent,
      size: AppButtonSize.sm,
      fullWidth: !isWide,
      loading: uploading,
      icon: RemixIcons.addLine,
      onPressed: uploading ? null : onPick,
      child: Text(uploading ? t.cloudUploading : t.cloudChooseFile),
    );

    return InkWell(
      borderRadius: AppRadius.mdAll,
      onTap: uploading ? null : onPick,
      child: AppCard(
        padding: AppCardPadding.md,
        borderColor: AppColors.line,
        child: isWide
            ? Row(
                children: [
                  icon,
                  const SizedBox(width: 14),
                  Expanded(child: text),
                  const SizedBox(width: 12),
                  button,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      icon,
                      const SizedBox(width: 12),
                      Expanded(child: text),
                    ],
                  ),
                  const SizedBox(height: 14),
                  button,
                ],
              ),
      ),
    );
  }
}

class CloudToolbar extends StatelessWidget {
  const CloudToolbar({
    super.key,
    required this.t,
    required this.isWide,
    required this.loading,
    required this.searchController,
    required this.filteredCount,
    required this.filteredBytes,
    required this.activeFilter,
    required this.onFilterChanged,
  });

  final AppStrings t;
  final bool isWide;
  final bool loading;
  final TextEditingController searchController;
  final int filteredCount;
  final int filteredBytes;
  final String activeFilter;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final filters = <(String key, String label)>[
      ('ALL', t.cloudFilterAll),
      ('IMAGE', t.cloudFilterImage),
      ('DOCUMENT', t.cloudFilterDoc),
      ('MEDIA', t.cloudFilterMedia),
    ];

    final summaryText = Text(
      t.cloudSummaryCount(
        filteredCount,
        CloudFileModel.formatBytes(filteredBytes, isEn: t.isEn),
      ),
      style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
    );

    final searchField = AppTextField(
      controller: searchController,
      hintText: t.cloudSearchHint,
      prefixIcon: RemixIcons.searchLine,
    );

    return AppCard(
      padding: AppCardPadding.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isWide)
            Row(
              children: [
                Expanded(child: searchField),
                if (!loading) ...[
                  const SizedBox(width: 16),
                  summaryText,
                ],
              ],
            )
          else ...[
            searchField,
            if (!loading) ...[
              const SizedBox(height: 8),
              summaryText,
            ],
          ],
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in filters) ...[
                  _FilterPill(
                    label: f.$2,
                    active: activeFilter == f.$1,
                    onTap: () => onFilterChanged(f.$1),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.pillAll,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.blue600 : AppColors.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(
            color: active ? AppColors.navy900 : AppColors.lineStrong,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            fontSize: 13.5,
            color: active ? AppColors.surface : AppColors.navy900,
          ),
        ),
      ),
    );
  }
}
