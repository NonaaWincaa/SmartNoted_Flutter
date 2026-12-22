import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/noti_mascot.dart';
import '../../domain/cloud_file_model.dart';
import 'cloud_file_card.dart';

class CloudSectionHeading extends StatelessWidget {
  const CloudSectionHeading({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Text(
          label.toUpperCase(),
          style: AppTextStyles.label.copyWith(
            color: AppColors.navy900,
            fontSize: 12,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.blueIce,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.blue600, width: 1),
          ),
          child: Text(
            '$count',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.blue600,
              fontWeight: FontWeight.w800,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }
}

class CloudEmptyState extends StatelessWidget {
  const CloudEmptyState({
    super.key,
    required this.t,
    required this.hasFilter,
    required this.query,
    required this.onReset,
  });

  final AppStrings t;
  final bool hasFilter;
  final String query;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: hasFilter ? t.cloudSearchEmptyTitle : t.cloudEmptyTitle,
      description: hasFilter ? t.cloudSearchEmptyDesc : t.cloudEmptyDesc,
      visual: NotiMascot(
        expression: query.isNotEmpty
            ? NotiExpression.bingung
            : NotiExpression.tidur,
        size: 72,
        decorative: true,
      ),
      actionLabel: hasFilter ? t.cloudResetFilter : null,
      onAction: hasFilter ? onReset : null,
    );
  }
}

class CloudFileGrid extends StatelessWidget {
  const CloudFileGrid({
    super.key,
    required this.files,
    required this.pinned,
    required this.maxWidth,
    required this.onOpen,
    required this.onTogglePin,
    required this.onDownload,
    required this.onRename,
    required this.onDelete,
  });

  final List<CloudFileModel> files;
  final bool pinned;
  final double maxWidth;
  final ValueChanged<CloudFileModel> onOpen;
  final ValueChanged<CloudFileModel> onTogglePin;
  final ValueChanged<CloudFileModel> onDownload;
  final ValueChanged<CloudFileModel> onRename;
  final ValueChanged<CloudFileModel> onDelete;

  @override
  Widget build(BuildContext context) {
    if (maxWidth < 520) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: files.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final file = files[index];
          return CloudFileListTile(
            file: file,
            pinned: pinned,
            onOpen: () => onOpen(file),
            onTogglePin: () => onTogglePin(file),
            onDownload: () => onDownload(file),
            onRename: () => onRename(file),
            onDelete: () => onDelete(file),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, _) {
        final crossCount = maxWidth >= 1000
            ? 5
            : maxWidth >= 760
            ? 4
            : maxWidth >= 520
            ? 3
            : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            crossAxisSpacing: 14,
            mainAxisSpacing: 16,
            childAspectRatio: 0.82,
          ),
          itemCount: files.length,
          itemBuilder: (context, index) {
            final f = files[index];
            return CloudFileCard(
              file: f,
              pinned: pinned,
              onOpen: () => onOpen(f),
              onTogglePin: () => onTogglePin(f),
              onDownload: () => onDownload(f),
              onRename: () => onRename(f),
              onDelete: () => onDelete(f),
            );
          },
        );
      },
    );
  }
}
