import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_language.dart';
import '../../core/l10n/app_translations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

enum ConfirmDialogTone { danger, primary }

/// Exact Flutter port of `frontend/src/components/ConfirmDialog.jsx` and
/// `ConfirmDialog.module.css`.
///
/// Use [ConfirmDialog.show] for destructive or high-impact confirmations
/// (delete user, change role, logout, delete Cloud file).
class ConfirmDialog extends ConsumerWidget {
  const ConfirmDialog({
    super.key,
    this.title,
    this.message,
    this.cancelLabel,
    this.confirmLabel,
    this.icon,
    this.tone = ConfirmDialogTone.danger,
    this.loading = false,
    this.onCancel,
    this.onConfirm,
  });

  final String? title;
  final String? message;
  final String? cancelLabel;
  final String? confirmLabel;
  final IconData? icon;
  final ConfirmDialogTone tone;
  final bool loading;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  /// Shows the confirmation dialog and returns `true` if confirmed.
  static Future<bool> show(
    BuildContext context, {
    String? title,
    String? message,
    String? cancelLabel,
    String? confirmLabel,
    IconData? icon,
    ConfirmDialogTone tone = ConfirmDialogTone.danger,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.modalBackdrop,
      builder: (dialogContext) => ConfirmDialog(
        title: title,
        message: message,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        icon: icon,
        tone: tone,
        onCancel: () => Navigator.of(dialogContext).pop(false),
        onConfirm: () => Navigator.of(dialogContext).pop(true),
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final isPrimary = tone == ConfirmDialogTone.primary;

    final iconBg = isPrimary ? AppColors.blue100 : AppColors.dangerTint;
    final iconColor = isPrimary ? AppColors.blue600 : AppColors.dangerDark;
    final confirmBg = isPrimary ? AppColors.navy800 : AppColors.dangerButton;
    final resolvedIcon = icon ??
        (isPrimary ? RemixIcons.informationLine : RemixIcons.deleteBin6Line);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line, width: 1),
            boxShadow: AppShadows.dialogShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: AppRadius.smAll,
                    ),
                    child: Icon(resolvedIcon, size: 20, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title ?? t.confirmDeleteTitle,
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 18,
                        color: AppColors.navy900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                message ?? t.confirmDeleteMessage,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.muted,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _DialogButton(
                    label: cancelLabel ?? t.cancel,
                    background: AppColors.blueIce,
                    foreground: AppColors.navy900,
                    borderColor: AppColors.line,
                    onPressed: loading ? null : onCancel,
                  ),
                  const SizedBox(width: 10),
                  _DialogButton(
                    label: confirmLabel ?? t.delete,
                    background: confirmBg,
                    foreground: AppColors.surface,
                    loading: loading,
                    onPressed: loading ? null : onConfirm,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.background,
    required this.foreground,
    this.borderColor,
    this.loading = false,
    this.onPressed,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return Opacity(
      opacity: disabled ? 0.65 : 1,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: borderColor != null
                  ? Border.all(color: borderColor!, width: 1)
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (loading) ...[
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(foreground),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: AppTextStyles.label.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
