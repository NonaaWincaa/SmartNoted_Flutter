import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';

/// Decorative per-page background matching `PageBackground.jsx` and
/// `PageBackground.module.css`:
/// - Page-specific tinted backdrop
/// - Subtle 24px dot-grid texture (`#0F1E5C` @ ~5.5% opacity)
/// - Slowly drifting organic corner blobs (scaled for mobile `<= 767px`)
/// - Faint rotated RemixIcon watermarks
class PageBackground extends StatefulWidget {
  const PageBackground({
    super.key,
    required this.page,
    required this.child,
  });

  final PageThemeKey page;
  final Widget child;

  @override
  State<PageBackground> createState() => _PageBackgroundState();
}

class _PageBackgroundState extends State<PageBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift;

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  (IconData, IconData) _iconsFor(PageThemeKey page) => switch (page) {
        PageThemeKey.dashboard => (
            RemixIcons.bookOpenLine,
            RemixIcons.sparklingLine,
          ),
        PageThemeKey.calendar => (
            RemixIcons.calendarCheckLine,
            RemixIcons.alarmLine,
          ),
        PageThemeKey.cloud => (
            RemixIcons.cloudLine,
            RemixIcons.folderOpenLine,
          ),
        PageThemeKey.collab => (
            RemixIcons.teamLine,
            RemixIcons.chatSmile2Line,
          ),
        PageThemeKey.profile => (
            RemixIcons.userSmileLine,
            RemixIcons.awardLine,
          ),
        PageThemeKey.admin => (
            RemixIcons.shieldStarLine,
            RemixIcons.barChartBoxLine,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final palette = PagePalette.forKey(widget.page);
    final (topIcon, bottomIcon) = _iconsFor(widget.page);
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return ColoredBox(
      color: palette.background,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(
                child: AnimatedBuilder(
                  animation: _drift,
                  builder: (context, _) {
                    final t = disableMotion ? 0.0 : _drift.value * 2 * math.pi;
                    final topOffset = Offset(
                      math.sin(t) * 8,
                      -math.sin(t) * 10,
                    );
                    final bottomOffset = Offset(
                      math.sin(t + 2.1) * 9,
                      -math.sin(t + 2.1) * 11,
                    );

                    return Stack(
                      children: [
                        // 24px dot-grid texture
                        const Positioned.fill(
                          child: CustomPaint(painter: _DotGridPainter()),
                        ),
                        // Top-right organic blob (mobile 220x210)
                        Positioned(
                          top: -80 + topOffset.dy,
                          right: -70 + topOffset.dx,
                          child: CustomPaint(
                            size: const Size(220, 210),
                            painter: _OrganicBlobPainter(
                              color: palette.accentBlob.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                        // Bottom-left organic blob (mobile 240x220)
                        Positioned(
                          bottom: -90 + bottomOffset.dy,
                          left: -80 + bottomOffset.dx,
                          child: CustomPaint(
                            size: const Size(240, 220),
                            painter: _OrganicBlobPainter(
                              color: palette.accentSoft.withValues(alpha: 0.85),
                              flip: true,
                            ),
                          ),
                        ),
                        // Faint rotated watermarks (mobile sizes 88 & 76)
                        Positioned(
                          top: 76,
                          right: 12,
                          child: Transform.rotate(
                            angle: 12 * math.pi / 180,
                            child: Icon(
                              topIcon,
                              size: 88,
                              color: palette.accent.withValues(alpha: 0.075),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 96,
                          left: 10,
                          child: Transform.rotate(
                            angle: -10 * math.pi / 180,
                            child: Icon(
                              bottomIcon,
                              size: 76,
                              color: palette.accent.withValues(alpha: 0.075),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.navy900.withValues(alpha: 0.055)
      ..style = PaintingStyle.fill;

    const spacing = 24.0;
    const radius = 0.9;

    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) => false;
}

class _OrganicBlobPainter extends CustomPainter {
  const _OrganicBlobPainter({required this.color, this.flip = false});

  final Color color;
  final bool flip;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = flip
        ? (Path()
          ..moveTo(w * 0.46, 0)
          ..cubicTo(w * 0.84, 0, w, h * 0.22, w, h * 0.56)
          ..cubicTo(w, h * 0.86, w * 0.72, h, w * 0.42, h)
          ..cubicTo(w * 0.14, h, 0, h * 0.76, 0, h * 0.44)
          ..cubicTo(0, h * 0.18, w * 0.16, 0, w * 0.46, 0)
          ..close())
        : (Path()
          ..moveTo(w * 0.58, 0)
          ..cubicTo(w * 0.88, 0, w, h * 0.28, w, h * 0.52)
          ..cubicTo(w, h * 0.82, w * 0.78, h, w * 0.46, h)
          ..cubicTo(w * 0.16, h, 0, h * 0.74, 0, h * 0.48)
          ..cubicTo(0, h * 0.18, w * 0.24, 0, w * 0.58, 0)
          ..close());

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _OrganicBlobPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.flip != flip;
}
