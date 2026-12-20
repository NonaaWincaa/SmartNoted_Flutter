import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class AuthFormAlertBanner extends StatelessWidget {
  const AuthFormAlertBanner({
    super.key,
    required this.message,
    required this.isSuccess,
  });

  final String message;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final bg = isSuccess ? AppColors.alertSuccessBg : AppColors.alertErrorBg;
    final border = isSuccess ? AppColors.mint500 : AppColors.coral500;
    final fg = isSuccess ? AppColors.mintNotifInk : AppColors.coralNotifInk;
    final icon = isSuccess
        ? RemixIcons.checkboxCircleLine
        : RemixIcons.errorWarningLine;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: border, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label.copyWith(color: fg, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}
