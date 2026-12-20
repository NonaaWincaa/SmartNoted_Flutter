import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_language.dart';
import '../../core/l10n/app_translations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Four supported mascot moods mirroring `frontend/src/components/Noti.jsx`.
enum NotiExpression {
  senang,
  semangat,
  bingung,
  tidur,
}

/// Exact vector [CustomPainter] port of `Noti.jsx` + `Noti.module.css`.
/// Includes floating motion, periodic blinking, pupil drift, hand wave,
/// sleeping `zZ` particles, confused `?`, and interactive tap bounce.
class NotiMascot extends ConsumerStatefulWidget {
  const NotiMascot({
    super.key,
    this.expression = NotiExpression.senang,
    this.size = 120,
    this.interactive = true,
    this.decorative = false,
  });

  final NotiExpression expression;
  final double size;
  final bool interactive;
  final bool decorative;

  @override
  ConsumerState<NotiMascot> createState() => _NotiMascotState();
}

class _NotiMascotState extends ConsumerState<NotiMascot>
    with TickerProviderStateMixin {
  late final AnimationController _loop;
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    // 17.6s covers clean multiples for float, blink, drift, wave, and sleep Z.
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 8800),
    )..repeat();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void dispose() {
    _loop.dispose();
    _bounce.dispose();
    super.dispose();
  }

  void _triggerBounce() {
    if (!widget.interactive) return;
    _bounce.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final showHands = widget.size >= 64;

    final mascot = AnimatedBuilder(
      animation: Listenable.merge([_loop, _bounce]),
      builder: (context, _) {
        return CustomPaint(
          size: Size.square(widget.size),
          painter: _NotiPainter(
            expression: widget.expression,
            showHands: showHands,
            phase: disableMotion ? 0.0 : _loop.value,
            bounceProgress: disableMotion ? 0.0 : _bounce.value,
          ),
        );
      },
    );

    final semanticsWrapped = widget.decorative
        ? ExcludeSemantics(child: mascot)
        : Semantics(
            image: true,
            label: t.notiAriaLabel(widget.expression.name),
            child: mascot,
          );

    if (!widget.interactive) return semanticsWrapped;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _triggerBounce,
      child: semanticsWrapped,
    );
  }
}

class _NotiPainter extends CustomPainter {
  const _NotiPainter({
    required this.expression,
    required this.showHands,
    required this.phase,
    required this.bounceProgress,
  });

  final NotiExpression expression;
  final bool showHands;
  final double phase; // 0..1 across 8.8s
  final double bounceProgress; // 0..1 across 320ms

  double _wave(double cycles) => math.sin(phase * 2 * math.pi * cycles);

  double _blinkScale() {
    // Two quick blinks per 8.8s cycle matching CSS notiBlink keyframes.
    if ((phase >= 0.35 && phase <= 0.39) ||
        (phase >= 0.93 && phase <= 0.97)) {
      final center = phase < 0.5 ? 0.37 : 0.95;
      final dist = (phase - center).abs() / 0.02;
      return 0.1 + 0.9 * dist.clamp(0.0, 1.0);
    }
    return 1.0;
  }

  double _pupilOffsetX() {
    // Gentle left-right gaze drift.
    final p = (phase * 1.4) % 1.0;
    if (p < 0.18 || p > 0.86) return 0;
    if (p < 0.38) return 2.5 * ((p - 0.18) / 0.20);
    if (p < 0.52) return 2.5;
    if (p < 0.72) return 2.5 - 5.0 * ((p - 0.52) / 0.20);
    return -2.5;
  }

  double _floatOffsetY() {
    return switch (expression) {
      NotiExpression.semangat => -4.0 - 4.0 * math.sin(phase * 2 * math.pi * 4),
      NotiExpression.tidur => -1.5 - 1.5 * math.sin(phase * 2 * math.pi * 1.8),
      _ => -2.5 - 2.5 * math.sin(phase * 2 * math.pi * 2.4),
    };
  }

  double _hopOffsetY() {
    if (bounceProgress <= 0 || bounceProgress >= 1) return 0;
    return -10.0 * math.sin(bounceProgress * math.pi);
  }

  double _rightHandAngle() {
    if (bounceProgress > 0 && bounceProgress < 1) {
      return (22 * math.pi / 180) * math.sin(bounceProgress * 2 * math.pi);
    }
    if (expression == NotiExpression.tidur) {
      return (3 * math.pi / 180) * _wave(1.7);
    }
    // Wave burst at start of each half-cycle, calm in between.
    final sub = (phase * 2.0) % 1.0;
    if (sub < 0.34) {
      return (20 * math.pi / 180) * math.sin((sub / 0.34) * 3 * math.pi);
    }
    return 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Match exact SVG viewBox mapping.
    final vb = showHands
        ? const Rect.fromLTWH(-16, -12, 162, 146)
        : const Rect.fromLTWH(0, 0, 130, 130);

    final scaleX = size.width / vb.width;
    final scaleY = size.height / vb.height;
    final scale = math.min(scaleX, scaleY);
    final dx = (size.width - vb.width * scale) / 2 - vb.left * scale;
    final dy = (size.height - vb.height * scale) / 2 - vb.top * scale;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    // Tap bounce + ambient float.
    canvas.translate(0, _hopOffsetY() + _floatOffsetY());

    final blueStroke = Paint()
      ..color = AppColors.blue600
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bodyFill = Paint()
      ..color = AppColors.blue100
      ..style = PaintingStyle.fill;

    final navyStroke = Paint()
      ..color = AppColors.navy900
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Hands (hidden when size < 64px)
    if (showHands) {
      // Left hand pivoting at (18, 78)
      canvas.save();
      canvas.translate(18, 78);
      canvas.rotate((3.5 * math.pi / 180) * _wave(1.8));
      canvas.translate(-18, -78);
      canvas.drawCircle(const Offset(7, 78), 11, bodyFill);
      canvas.drawCircle(const Offset(7, 78), 11, blueStroke);
      canvas.restore();

      // Right hand pivoting at (112, 76)
      canvas.save();
      canvas.translate(112, 76);
      canvas.rotate(_rightHandAngle());
      canvas.translate(-112, -76);
      canvas.drawCircle(const Offset(123, 72), 11, bodyFill);
      canvas.drawCircle(const Offset(123, 72), 11, blueStroke);
      canvas.restore();
    }

    // Hair tuft (jambul)
    final hairPath = Path()
      ..moveTo(52, 15)
      ..quadraticBezierTo(61, 2, 69, 11)
      ..quadraticBezierTo(75, 4, 82, 15);
    canvas.drawPath(hairPath, blueStroke);

    // Head / Body circle
    canvas.drawCircle(const Offset(65, 65), 52, bodyFill);
    canvas.drawCircle(const Offset(65, 65), 52, blueStroke);

    // Soft highlight on top-left of head
    final headShine = Path()
      ..moveTo(36, 31)
      ..quadraticBezierTo(50, 20, 68, 20);
    canvas.drawPath(
      headShine,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Glasses frames & arms
    canvas.drawLine(const Offset(16, 54), const Offset(28, 54), navyStroke);
    canvas.drawLine(const Offset(102, 54), const Offset(114, 54), navyStroke);

    final glassFill = Paint()
      ..color = Colors.white.withValues(alpha: 0.62)
      ..style = PaintingStyle.fill;
    final leftLens = RRect.fromRectAndRadius(
      const Rect.fromLTWH(28, 42, 32, 28),
      const Radius.circular(10),
    );
    final rightLens = RRect.fromRectAndRadius(
      const Rect.fromLTWH(70, 42, 32, 28),
      const Radius.circular(10),
    );
    canvas.drawRRect(leftLens, glassFill);
    canvas.drawRRect(leftLens, navyStroke);
    canvas.drawRRect(rightLens, glassFill);
    canvas.drawRRect(rightLens, navyStroke);

    // Glasses bridge
    final bridge = Path()
      ..moveTo(60, 54)
      ..quadraticBezierTo(65, 51, 70, 54);
    canvas.drawPath(bridge, navyStroke);

    // Lens glints
    final lensShine = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(34, 50), const Offset(39, 46), lensShine);
    canvas.drawLine(const Offset(76, 50), const Offset(81, 46), lensShine);

    // Expression-specific details
    switch (expression) {
      case NotiExpression.senang:
        _drawBlush(canvas);
        _drawPupils(canvas, leftCy: 56, rightCy: 56);
        _drawSmile(
          canvas,
          left: const Offset(49, 77),
          ctrl: const Offset(65, 92),
          right: const Offset(81, 77),
          strokeWidth: 3.6,
        );
      case NotiExpression.semangat:
        _drawBlush(canvas);
        final eyeArc = Paint()
          ..color = AppColors.navy900
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.8
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
          Path()
            ..moveTo(36, 59)
            ..quadraticBezierTo(44, 47, 52, 59),
          eyeArc,
        );
        canvas.drawPath(
          Path()
            ..moveTo(78, 59)
            ..quadraticBezierTo(86, 47, 94, 59),
          eyeArc,
        );
        _drawSmile(
          canvas,
          left: const Offset(50, 77),
          ctrl: const Offset(65, 94),
          right: const Offset(80, 77),
          strokeWidth: 3.8,
        );
      case NotiExpression.bingung:
        final browPaint = Paint()
          ..color = AppColors.navy900
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(35, 38), const Offset(52, 40), browPaint);
        canvas.drawLine(const Offset(78, 39), const Offset(95, 34), browPaint);
        _drawPupils(canvas, leftCy: 56, rightCy: 54);
        final wavyMouth = Path()
          ..moveTo(54, 81)
          ..quadraticBezierTo(59, 77, 65, 81)
          ..quadraticBezierTo(71, 85, 76, 81);
        canvas.drawPath(
          wavyMouth,
          Paint()
            ..color = AppColors.navy900
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );
        _drawQuestionMark(canvas);
      case NotiExpression.tidur:
        final closedEye = Paint()
          ..color = AppColors.navy900
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
          Path()
            ..moveTo(36, 56)
            ..quadraticBezierTo(44, 62, 52, 56),
          closedEye,
        );
        canvas.drawPath(
          Path()
            ..moveTo(78, 56)
            ..quadraticBezierTo(86, 62, 94, 56),
          closedEye,
        );
        canvas.drawPath(
          Path()
            ..moveTo(60, 80)
            ..quadraticBezierTo(65, 84, 70, 80),
          Paint()
            ..color = AppColors.navy900
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round,
        );
        _drawSleepZs(canvas);
    }

    canvas.restore();
  }

  void _drawBlush(Canvas canvas) {
    final blush = Paint()
      ..color = AppColors.coral500.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(32, 76), width: 15, height: 8),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(98, 76), width: 15, height: 8),
      blush,
    );
  }

  void _drawPupils(Canvas canvas, {required double leftCy, required double rightCy}) {
    final driftX = _pupilOffsetX();
    final scaleY = _blinkScale();
    final pupilPaint = Paint()..color = AppColors.navy900;
    final glintPaint = Paint()..color = Colors.white;

    for (final center in [Offset(44 + driftX, leftCy), Offset(86 + driftX, rightCy)]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(1.0, scaleY);
      canvas.drawCircle(Offset.zero, 5.8, pupilPaint);
      canvas.drawCircle(const Offset(2.2, -2.2), 2.1, glintPaint);
      canvas.drawCircle(const Offset(-1.9, 2.1), 0.95, glintPaint);
      canvas.restore();
    }
  }

  void _drawSmile(
    Canvas canvas, {
    required Offset left,
    required Offset ctrl,
    required Offset right,
    required double strokeWidth,
  }) {
    final pulse = 1.0 + 0.03 * (1 + _wave(2.3));
    final cx = (left.dx + right.dx) / 2;
    final cy = (left.dy + ctrl.dy) / 2;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(pulse);
    canvas.translate(-cx, -cy);
    final path = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, right.dx, right.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.navy900
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _drawQuestionMark(Canvas canvas) {
    final dy = -2.5 - 2.5 * _wave(3.2);
    final angle = (7 * math.pi / 180) * _wave(3.2);

    canvas.save();
    canvas.translate(115, 16 + dy);
    canvas.rotate(angle);

    // Stroke outline + amber fill matching Noti.jsx paintOrder="stroke".
    final strokePainter = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          fontFamily: AppTextStyles.displayFont,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..color = AppColors.navy900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final fillPainter = TextPainter(
      text: const TextSpan(
        text: '?',
        style: TextStyle(
          fontFamily: AppTextStyles.displayFont,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: AppColors.sun400,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = Offset(-strokePainter.width / 2, -strokePainter.height / 2);
    strokePainter.paint(canvas, offset);
    fillPainter.paint(canvas, offset);
    canvas.restore();
  }

  void _drawSleepZs(Canvas canvas) {
    void paintZ(String glyph, double x, double baseY, double fontSize, double offsetPhase) {
      final p = ((phase * 3.1) + offsetPhase) % 1.0;
      final opacity = p < 0.3
          ? (p / 0.3)
          : p < 0.7
              ? 1.0
              : ((1.0 - p) / 0.3);
      final dy = 4.0 - 18.0 * p;
      final scale = 0.85 + 0.2 * p;

      final tp = TextPainter(
        text: TextSpan(
          text: glyph,
          style: TextStyle(
            fontFamily: AppTextStyles.displayFont,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: AppColors.blue600.withValues(alpha: opacity.clamp(0.0, 1.0)),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(x, baseY + dy);
      canvas.scale(scale);
      tp.paint(canvas, Offset(0, -tp.height));
      canvas.restore();
    }

    paintZ('z', 104, 30, 16, 0.0);
    paintZ('Z', 115, 20, 21, 0.43);
  }

  @override
  bool shouldRepaint(covariant _NotiPainter oldDelegate) =>
      oldDelegate.expression != expression ||
      oldDelegate.showHands != showHands ||
      oldDelegate.phase != phase ||
      oldDelegate.bounceProgress != bounceProgress;
}
