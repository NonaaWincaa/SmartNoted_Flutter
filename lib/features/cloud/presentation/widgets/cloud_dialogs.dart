import 'package:flutter/material.dart';

import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/cloud_file_model.dart';
import 'cloud_file_style.dart';

Future<String?> showCloudRenameDialog(
  BuildContext context, {
  required AppStrings t,
  required String currentTitle,
}) async {
  final ctrl = TextEditingController(text: currentTitle);
  final nextTitle = await showDialog<String>(
    context: context,
    barrierColor: AppColors.modalBackdrop,
    builder: (dialogCtx) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: const BorderSide(color: AppColors.navy900, width: 2),
      ),
      title: Text(
        t.cloudRenameTitle,
        style: AppTextStyles.cardTitle.copyWith(fontSize: 19),
      ),
      content: AppTextField(
        controller: ctrl,
        label: t.cloudRenameLabel,
        hintText: t.cloudRenameHint,
        prefixIcon: RemixIcons.pencilLine,
      ),
      actions: [
        AppButton(
          size: AppButtonSize.sm,
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(dialogCtx).pop(),
          child: Text(t.cancel),
        ),
        AppButton(
          size: AppButtonSize.sm,
          onPressed: () => Navigator.of(dialogCtx).pop(ctrl.text.trim()),
          child: Text(t.save),
        ),
      ],
    ),
  );
  ctrl.dispose();
  return nextTitle;
}

void showCloudPreviewDialog(
  BuildContext context, {
  required AppStrings t,
  required CloudFileModel file,
  required VoidCallback onDownload,
}) {
  final bg = cloudToneBg(file);
  final fg = cloudToneFg(file);
  showDialog<void>(
    context: context,
    barrierColor: AppColors.modalBackdrop,
    builder: (dialogCtx) => Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: const BorderSide(color: AppColors.navy900, width: 2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AppBadge(
                    label: file.badgeLabel,
                    backgroundColor: bg,
                    textColor: fg,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      file.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      RemixIcons.closeLine,
                      color: AppColors.navy900,
                    ),
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadius.mdAll,
                  border: Border.all(color: AppColors.lineStrong, width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: file.isImage && file.resolvedUrl.isNotEmpty
                    ? Image.network(
                        file.resolvedUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) =>
                            CloudFileThumbIcon(file: file),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CloudFileThumbIcon(file: file, size: 52),
                          const SizedBox(height: 10),
                          Text(
                            t.cloudPreviewHint,
                            style: AppTextStyles.small,
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 14),
              Text(
                '${CloudFileModel.formatBytes(file.sizeBytes, isEn: t.isEn)}'
                '${file.createdAt != null ? ' · ${CloudFileModel.formatRelativeTime(file.createdAt, isEn: t.isEn)}' : ''}',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      icon: RemixIcons.download2Line,
                      size: AppButtonSize.sm,
                      onPressed: () {
                        Navigator.of(dialogCtx).pop();
                        onDownload();
                      },
                      child: Text(t.cloudDownloadBtn),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
