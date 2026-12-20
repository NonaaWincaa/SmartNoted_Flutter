import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../domain/cloud_file_model.dart';

Color cloudToneBg(CloudFileModel file) {
  if (file.isPdf) return AppColors.filePdfBg;
  if (file.isSpreadsheet) return AppColors.fileSheetBg;
  if (file.isImage) return AppColors.fileImageBg;
  if (file.isMedia) return AppColors.fileMediaBg;
  if (file.isDocument) return AppColors.blue100;
  return AppColors.systemSoft;
}

Color cloudToneFg(CloudFileModel file) {
  if (file.isPdf) return AppColors.filePdfFg;
  if (file.isSpreadsheet) return AppColors.fileSheetFg;
  if (file.isImage) return AppColors.mintDark;
  if (file.isMedia) return AppColors.sunInk;
  if (file.isDocument) return AppColors.blue600;
  return AppColors.muted;
}

class CloudFileThumbIcon extends StatelessWidget {
  const CloudFileThumbIcon({super.key, required this.file, this.size = 34});

  final CloudFileModel file;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fg = cloudToneFg(file);
    final icon = file.isPdf
        ? RemixIcons.filePdf2Line
        : file.isSpreadsheet
            ? RemixIcons.fileExcel2Line
            : file.isImage
                ? RemixIcons.image2Line
                : file.isAudio
                    ? RemixIcons.music2Line
                    : file.isVideo
                        ? RemixIcons.filmLine
                        : file.isDocument
                            ? RemixIcons.fileTextLine
                            : RemixIcons.file3Line;

    return Center(
      child: Container(
        width: size + 22,
        height: size + 22,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: fg.withValues(alpha: 0.35), width: 1.5),
        ),
        child: Icon(icon, size: size, color: fg),
      ),
    );
  }
}
