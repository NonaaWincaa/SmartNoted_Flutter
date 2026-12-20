import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum AppCardPadding { none, sm, md, lg }

/// Exact Flutter port of `frontend/src/components/Card.jsx` and
/// `Card.module.css`:
/// - `#FFFFFF` surface
/// - `2px` `#DDE5F5` border (customizable via [borderColor])
/// - `18px` border radius (customizable via [borderRadius])
/// - Hard `0 4px 0 #BDC9E1` shadow (no blur, no Material elevation)
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = AppCardPadding.md,
    this.customPadding,
    this.backgroundColor = AppColors.surface,
    this.borderColor = AppColors.line,
    this.shadowColor = AppColors.lineStrong,
    this.borderRadius = AppRadius.mdAll,
    this.hoverable = false,
    this.onTap,
  });

  final Widget child;
  final AppCardPadding padding;
  final EdgeInsetsGeometry? customPadding;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final BorderRadius borderRadius;
  final bool hoverable;
  final VoidCallback? onTap;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;

  EdgeInsetsGeometry get _resolvedPadding =>
      widget.customPadding ??
      switch (widget.padding) {
        AppCardPadding.none => EdgeInsets.zero,
        AppCardPadding.sm => const EdgeInsets.all(12),
        AppCardPadding.md => const EdgeInsets.all(24),
        AppCardPadding.lg => const EdgeInsets.all(32),
      };

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;
    final offsetY = _pressed && interactive ? 2.0 : 0.0;
    final shadowY = _pressed && interactive ? 2.0 : 4.0;

    final card = AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.easeOutSnappy,
      transform: Matrix4.translationValues(0, offsetY, 0),
      padding: _resolvedPadding,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: widget.borderRadius,
        border: Border.all(
          color: widget.borderColor,
          width: AppBorders.width,
        ),
        boxShadow: AppShadows.hardOffset(widget.shadowColor, shadowY),
      ),
      child: widget.child,
    );

    if (!interactive) return card;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: card,
    );
  }
}
