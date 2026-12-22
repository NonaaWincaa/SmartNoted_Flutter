import 'package:flutter/material.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../admin_shared.dart';

class AdminMessagePreviewCard extends StatelessWidget {
  const AdminMessagePreviewCard({
    super.key,
    required this.s,
    required this.isEn,
    required this.type,
    required this.title,
    required this.body,
    required this.level,
    required this.typeMeta,
    required this.typeLabel,
  });

  final AppStrings s;
  final bool isEn;
  final String type;
  final String title;
  final String body;
  final String level;
  final (IconData, Color, Color, Color) Function(String, bool) typeMeta;
  final String Function(String, bool) typeLabel;

  @override
  Widget build(BuildContext context) {
    final isImportant = level == 'penting';
    final (IconData pIcon, Color pAccent, Color pSoft, Color pInk) =
        isImportant
            ? (
                Icons.notification_important, // Fallback if RemixIcons not passed, but I'll use values
                AppColors.coral500,
                AppColors.coralNotifSoft,
                AppColors.coralNotifInk,
              )
            : typeMeta(type, isEn);

    // Re-getting icons from typeMeta or using standard ones for safety
    final (IconData actualIcon, _, _, _) = typeMeta(type, isEn);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.adminNotificationPreviewTitle,
          style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
        ),
        const SizedBox(height: 2),
        Text(
          s.adminNotificationPreviewDesc,
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.smAll,
            border: Border.all(color: pAccent, width: 2),
            boxShadow: AppShadows.hardOffset(AppColors.lineStrong, 3),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: pSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: pAccent, width: 1.5),
                ),
                child: Icon(actualIcon, size: 18, color: pInk),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        AdminPill(
                          label: typeLabel(type, isEn),
                          bg: pSoft,
                          fg: pInk,
                        ),
                        if (isImportant)
                          AdminPill.danger(s.adminImportantLabel),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title.isNotEmpty
                          ? title
                          : s.adminMessageTitlePreview,
                      style: AppTextStyles.label.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      body.isNotEmpty
                          ? body
                          : s.adminMessageBodyPreview,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.adminJustNow,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
