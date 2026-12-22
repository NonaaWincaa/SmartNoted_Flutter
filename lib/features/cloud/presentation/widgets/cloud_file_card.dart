import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/cloud_file_model.dart';
import 'cloud_file_style.dart';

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
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.cardTitle.copyWith(fontSize: 17)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.sun400,
            borderRadius: AppRadius.pillAll,
            border: Border.all(color: AppColors.navy900, width: 1.5),
          ),
          child: Text(
            '$count',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.navy900,
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
            ),
          ),
        ),
      ],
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
    final cols = maxWidth >= 960
        ? 4
        : maxWidth >= 680
        ? 3
        : maxWidth >= 294
        ? 2
        : 1;
    const gap = 14.0;
    final cardWidth = ((maxWidth - gap * (cols - 1)) / cols).clamp(
      140.0,
      420.0,
    );

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      alignment: WrapAlignment.start,
      children: [
        for (final file in files)
          SizedBox(
            width: cardWidth,
            child: CloudFileCard(
              file: file,
              pinned: pinned,
              onOpen: () => onOpen(file),
              onTogglePin: () => onTogglePin(file),
              onDownload: () => onDownload(file),
              onRename: () => onRename(file),
              onDelete: () => onDelete(file),
            ),
          ),
      ],
    );
  }
}

class CloudFileListTile extends ConsumerWidget {
  const CloudFileListTile({
    super.key,
    required this.file,
    required this.pinned,
    required this.onOpen,
    required this.onTogglePin,
    required this.onDownload,
    required this.onRename,
    required this.onDelete,
  });

  final CloudFileModel file;
  final bool pinned;
  final VoidCallback onOpen;
  final VoidCallback onTogglePin;
  final VoidCallback onDownload;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final bg = cloudToneBg(file);
    final fg = cloudToneFg(file);
    final thumbUrl = file.resolvedThumbUrl;
    final uploaded = CloudFileModel.formatRelativeTime(
      file.createdAt,
      isEn: t.isEn,
    );
    final sizeText = file.sizeBytes > 0
        ? CloudFileModel.formatBytes(file.sizeBytes, isEn: t.isEn)
        : file.sizeLabel;

    return InkWell(
      borderRadius: AppRadius.mdAll,
      onTap: onOpen,
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(
            color: pinned ? AppColors.sun400 : AppColors.line,
            width: 2,
          ),
          boxShadow: AppShadows.hardOffset(
            pinned
                ? AppColors.sun400.withValues(alpha: 0.45)
                : AppColors.lineStrong,
            3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: fg.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (thumbUrl.isNotEmpty)
                        Image.network(
                          thumbUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              CloudFileThumbIcon(file: file, size: 24),
                        )
                      else
                        CloudFileThumbIcon(file: file, size: 24),
                      Positioned(
                        top: 3,
                        left: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.94),
                            borderRadius: AppRadius.pillAll,
                            border: Border.all(color: fg, width: 1),
                          ),
                          child: Text(
                            file.badgeLabel,
                            maxLines: 1,
                            style: AppTextStyles.caption.copyWith(
                              color: fg,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        file.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          fontSize: 13,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            sizeText,
                            style: AppTextStyles.caption.copyWith(fontSize: 11),
                          ),
                          if (uploaded.isNotEmpty) ...[
                            Text(
                              '•',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              uploaded,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _PinButton(pinned: pinned, onTap: onTogglePin),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onDownload,
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppColors.blue100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.blue500,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            RemixIcons.download2Line,
                            size: 14,
                            color: AppColors.blue600,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                t.cloudGetBtn,
                                maxLines: 1,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.blue600,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _MiniIconBtn(
                  icon: RemixIcons.pencilLine,
                  color: AppColors.muted,
                  onTap: onRename,
                ),
                const SizedBox(width: 8),
                _MiniIconBtn(
                  icon: RemixIcons.deleteBin6Line,
                  color: AppColors.dangerDark,
                  onTap: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CloudFileCard extends ConsumerWidget {
  const CloudFileCard({
    super.key,
    required this.file,
    required this.pinned,
    required this.onOpen,
    required this.onTogglePin,
    required this.onDownload,
    required this.onRename,
    required this.onDelete,
  });

  final CloudFileModel file;
  final bool pinned;
  final VoidCallback onOpen;
  final VoidCallback onTogglePin;
  final VoidCallback onDownload;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final titleScale = MediaQuery.textScalerOf(context).scale(13) / 13;
    final reservedTitleHeight = 13 * 1.25 * 2 * titleScale;
    final bg = cloudToneBg(file);
    final fg = cloudToneFg(file);
    final thumbUrl = file.resolvedThumbUrl;
    final uploaded = CloudFileModel.formatRelativeTime(
      file.createdAt,
      isEn: t.isEn,
    );
    final sizeText = file.sizeBytes > 0
        ? CloudFileModel.formatBytes(file.sizeBytes, isEn: t.isEn)
        : file.sizeLabel;

    return InkWell(
      borderRadius: AppRadius.mdAll,
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(
            color: pinned ? AppColors.sun400 : AppColors.line,
            width: 2,
          ),
          boxShadow: AppShadows.hardOffset(
            pinned
                ? AppColors.sun400.withValues(alpha: 0.45)
                : AppColors.lineStrong,
            3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, thumbConstraints) {
                final thumbHeight = thumbConstraints.maxWidth < 150
                    ? 96.0
                    : 112.0;
                return Container(
                  height: thumbHeight,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: AppRadius.smAll,
                    border: Border.all(
                      color: fg.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (thumbUrl.isNotEmpty)
                        Image.network(
                          thumbUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              CloudFileThumbIcon(file: file),
                        )
                      else
                        CloudFileThumbIcon(file: file),
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.94),
                            borderRadius: AppRadius.pillAll,
                            border: Border.all(color: fg, width: 1.2),
                          ),
                          child: Text(
                            file.badgeLabel,
                            style: AppTextStyles.caption.copyWith(
                              color: fg,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: GestureDetector(
                          onTap: onTogglePin,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: pinned
                                  ? AppColors.sun400
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: pinned
                                    ? AppColors.navy900
                                    : AppColors.lineStrong,
                                width: 1.5,
                              ),
                              boxShadow: pinned
                                  ? const [
                                      BoxShadow(
                                        color: AppColors.navy900,
                                        offset: Offset(0, 2),
                                        blurRadius: 0,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              pinned
                                  ? RemixIcons.pushpinFill
                                  : RemixIcons.pushpinLine,
                              size: 15,
                              color: pinned
                                  ? AppColors.navy900
                                  : AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: reservedTitleHeight,
              child: Text(
                file.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(fontSize: 13, height: 1.25),
              ),
            ),
            const SizedBox(height: 4),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sizeText,
                  style: AppTextStyles.caption.copyWith(fontSize: 11),
                ),
                if (uploaded.isNotEmpty)
                  Text(
                    uploaded,
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, actionConstraints) {
                final download = InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onDownload,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.blue100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.blue500, width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          RemixIcons.download2Line,
                          size: 14,
                          color: AppColors.blue600,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              t.cloudGetBtn,
                              maxLines: 1,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.blue600,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
                if (actionConstraints.maxWidth < 170) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      download,
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _MiniIconBtn(
                            icon: RemixIcons.pencilLine,
                            color: AppColors.muted,
                            onTap: onRename,
                          ),
                          const SizedBox(width: 6),
                          _MiniIconBtn(
                            icon: RemixIcons.deleteBin6Line,
                            color: AppColors.dangerDark,
                            onTap: onDelete,
                          ),
                        ],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: download),
                    const SizedBox(width: 5),
                    _MiniIconBtn(
                      icon: RemixIcons.pencilLine,
                      color: AppColors.muted,
                      onTap: onRename,
                    ),
                    const SizedBox(width: 5),
                    _MiniIconBtn(
                      icon: RemixIcons.deleteBin6Line,
                      color: AppColors.dangerDark,
                      onTap: onDelete,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PinButton extends StatelessWidget {
  const _PinButton({required this.pinned, required this.onTap});

  final bool pinned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: pinned ? AppColors.sun400 : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: pinned ? AppColors.navy900 : AppColors.lineStrong,
            width: 1.5,
          ),
        ),
        child: Icon(
          pinned ? RemixIcons.pushpinFill : RemixIcons.pushpinLine,
          size: 17,
          color: pinned ? AppColors.navy900 : AppColors.muted,
        ),
      ),
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  const _MiniIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.lineStrong, width: 1.5),
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}
