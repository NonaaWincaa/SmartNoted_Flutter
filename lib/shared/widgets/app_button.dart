import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

enum AppButtonVariant { primary, accent, secondary, danger }

enum AppButtonSize { sm, md, lg }

/// Exact Flutter port of `frontend/src/components/Button.jsx` and
/// `Button.module.css`:
/// - 2px `#0F1E5C` outer border (`#BDC9E1` when disabled)
/// - Inner face raised `-4px` with a hard `0 4px 0` shadow (no blur)
/// - Shifts down `4px` on press with shadow collapsing to `0 0 0`
/// - Supports `primary`, `accent`, `secondary`, `danger`, `sm`/`md`/`lg`,
///   `pill`, `disabled`, `loading`, and `fullWidth`.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.pill = false,
    this.loading = false,
    this.fullWidth = false,
    this.icon,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool pill;
  final bool loading;
  final bool fullWidth;
  final IconData? icon;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  Widget build(BuildContext context) {
    final palette = context.pagePalette;
    final radius = widget.pill ? AppRadius.pillAll : AppRadius.smAll;

    final (Color bg, Color fg, Color shadowColor) = !_enabled
        ? (AppColors.line, AppColors.muted, AppColors.lineStrong)
        : switch (widget.variant) {
            AppButtonVariant.primary => (
                palette.accent,
                AppColors.surface,
                AppColors.navy900,
              ),
            AppButtonVariant.accent => (
                AppColors.sun400,
                AppColors.navy900,
                AppColors.navy900,
              ),
            AppButtonVariant.secondary => (
                AppColors.surface,
                AppColors.navy900,
                AppColors.lineStrong,
              ),
            AppButtonVariant.danger => (
                AppColors.coral500,
                AppColors.surface,
                AppColors.navy900,
              ),
          };

    final (EdgeInsets padding, double fontSize, double iconSize) =
        switch (widget.size) {
      AppButtonSize.sm => (
          const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          14.0,
          16.0,
        ),
      AppButtonSize.md => (
          const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          16.0,
          18.0,
        ),
      AppButtonSize.lg => (
          const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          18.0,
          20.0,
        ),
    };

    final double lift = !_enabled ? 0 : (_pressed ? 0 : -4);
    final double shadowY = !_enabled ? 2 : (_pressed ? 0 : 4);
    final borderColor = _enabled ? AppColors.navy900 : AppColors.lineStrong;

    final faceContent = Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading) ...[
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: iconSize, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: DefaultTextStyle(
            style: TextStyle(
              fontFamily: AppTextStyles.sansFont,
              fontWeight: FontWeight.w700,
              fontSize: fontSize,
              color: fg,
              height: 1.2,
            ),
            child: widget.child,
          ),
        ),
      ],
    );

    final buttonWidget = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
      onTap: _enabled ? widget.onPressed : null,
      child: Semantics(
        button: true,
        enabled: _enabled,
        child: Padding(
          // Reserve top space so the -4px lifted face never clips inside tight layouts.
          padding: const EdgeInsets.only(top: 4),
          child: Container(
            width: widget.fullWidth ? double.infinity : null,
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTapTarget,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: radius,
              border: Border.all(color: borderColor, width: AppBorders.width),
            ),
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOutSnappy,
              transform: Matrix4.translationValues(0, lift, 0),
              padding: padding,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    offset: Offset(0, shadowY),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: faceContent,
            ),
          ),
        ),
      ),
    );

    return buttonWidget;
  }
}
