import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/noti_mascot.dart';

class HomeFeatureData {
  const HomeFeatureData({
    required this.tag,
    required this.title,
    required this.text,
    required this.bg,
    required this.accent,
    required this.iconBg,
    required this.tagBg,
    required this.tagFg,
    required this.icon,
    required this.expression,
    required this.floatDelaySec,
    required this.notiDelaySec,
  });

  final String tag;
  final String title;
  final String text;
  final Color bg;
  final Color accent;
  final Color iconBg;
  final Color tagBg;
  final Color tagFg;
  final IconData icon;
  final NotiExpression expression;
  final double floatDelaySec;
  final double notiDelaySec;
}

double _pingPongEaseInOut(double raw) {
  final p = raw % 1.0;
  final half = p <= 0.5 ? p * 2.0 : (1.0 - p) * 2.0;
  return Curves.easeInOut.transform(half);
}

/// Mirrors React's progressive-enhancement scroll reveal (`Home.jsx` +
/// `.revealInit` / `.visible` in `Home.module.css`).
class FeatureScrollReveal extends StatefulWidget {
  const FeatureScrollReveal({
    super.key,
    required this.scrollController,
    required this.child,
    this.translateOnReveal = false,
  });

  final ScrollController scrollController;
  final Widget child;
  final bool translateOnReveal;

  @override
  State<FeatureScrollReveal> createState() => _FeatureScrollRevealState();
}

class _FeatureScrollRevealState extends State<FeatureScrollReveal> {
  final _key = GlobalKey();
  bool _visible = true;
  bool _initialized = false;
  bool _listening = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _stopListening();
      _visible = true;
      _initialized = true;
      return;
    }
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkInitial());
    }
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  void _stopListening() {
    if (_listening) {
      widget.scrollController.removeListener(_onScroll);
      _listening = false;
    }
  }

  void _checkInitial() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final viewportH = MediaQuery.sizeOf(context).height;
    // Match Home.jsx: only hide elements well below the fold (92% of viewport).
    if (top > viewportH * 0.92) {
      setState(() => _visible = false);
      widget.scrollController.addListener(_onScroll);
      _listening = true;
    }
  }

  void _onScroll() {
    if (!mounted || _visible) return;
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    final viewportH = MediaQuery.sizeOf(context).height;
    // Match IntersectionObserver rootMargin: "0px 0px -24px 0px".
    if (top <= viewportH - 24 && bottom >= 0) {
      _stopListening();
      setState(() => _visible = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final show = reduce || _visible;
    final targetDy = (!show && widget.translateOnReveal) ? 18.0 : 0.0;

    return RepaintBoundary(
      key: _key,
      child: AnimatedOpacity(
        opacity: show ? 1.0 : 0.0,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 450),
        curve: Curves.ease,
        child: widget.translateOnReveal
            ? TweenAnimationBuilder<double>(
                tween: Tween<double>(end: targetDy),
                duration:
                    reduce ? Duration.zero : const Duration(milliseconds: 450),
                curve: Curves.ease,
                builder: (_, dy, child) => Transform.translate(
                  offset: Offset(0, dy),
                  child: child,
                ),
                child: widget.child,
              )
            : widget.child,
      ),
    );
  }
}

class HomeFeatureCard extends StatefulWidget {
  const HomeFeatureCard({
    super.key,
    required this.feature,
    this.minHeight,
  });

  final HomeFeatureData feature;
  final double? minHeight;

  @override
  State<HomeFeatureCard> createState() => _HomeFeatureCardState();
}

class _HomeFeatureCardState extends State<HomeFeatureCard>
    with TickerProviderStateMixin {
  static const _floatDuration = Duration(seconds: 4);
  static const _notiDuration = Duration(seconds: 6);

  AnimationController? _floatCtrl;
  AnimationController? _notiCtrl;
  bool _pressed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _floatCtrl?.dispose();
      _floatCtrl = null;
      _notiCtrl?.dispose();
      _notiCtrl = null;
    } else {
      _floatCtrl ??= AnimationController(
        vsync: this,
        duration: _floatDuration,
      )..repeat();
      _notiCtrl ??= AnimationController(
        vsync: this,
        duration: _notiDuration,
      )..repeat();
    }
  }

  @override
  void dispose() {
    _floatCtrl?.dispose();
    _notiCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.feature;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final floatOffsetPhase = f.floatDelaySec.abs() / 4.0;
    final notiOffsetPhase = f.notiDelaySec.abs() / 6.0;

    final notiWatermark = Opacity(
      opacity: 0.14,
      child: NotiMascot(
        size: 56,
        expression: f.expression,
        interactive: false,
        decorative: true,
      ),
    );

    final animatedNoti = _notiCtrl != null
        ? RepaintBoundary(
            child: AnimatedBuilder(
              animation: _notiCtrl!,
              child: notiWatermark,
              builder: (_, child) {
                final t = _pingPongEaseInOut(_notiCtrl!.value + notiOffsetPhase);
                return Transform.translate(
                  offset: Offset(0, -8.0 * t),
                  child: Transform.rotate(
                    angle: (4.0 * t) * math.pi / 180.0,
                    child: child,
                  ),
                );
              },
            ),
          )
        : notiWatermark;

    final cardBody = AnimatedContainer(
      duration: reduce ? Duration.zero : AppMotion.normal,
      curve: AppMotion.easeOutSnappy,
      transform:
          Matrix4.translationValues(0, _pressed && !reduce ? -4.0 : 0.0, 0),
      constraints: widget.minHeight != null
          ? BoxConstraints(minHeight: widget.minHeight!)
          : null,
      decoration: BoxDecoration(
        color: f.bg,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.lineStrong, width: 2),
        boxShadow:
            _pressed && !reduce ? AppShadows.card3dHover : AppShadows.card3d,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg - 2),
        child: Stack(
          children: [
            // Thick colored top stripe matching Home.module.css border-top: 6px
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(height: 6, color: f.accent),
            ),
            // Faint Noti watermark bottom-right (floatNoti 6s ease-in-out)
            Positioned(
              right: 8,
              bottom: 6,
              child: animatedNoti,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: f.iconBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.navy900,
                            width: 2,
                          ),
                        ),
                        child: Icon(f.icon, size: 24, color: f.tagFg),
                      ),
                      const Spacer(),
                      Transform.rotate(
                        angle: 2 * math.pi / 180,
                        child: AppBadge(
                          label: f.tag,
                          backgroundColor: f.tagBg,
                          textColor: f.tagFg,
                          borderColor: AppColors.navy900,
                          fontSize: 12,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    f.title,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(right: 28),
                    child: Text(
                      f.text,
                      style: AppTextStyles.bodyMuted.copyWith(fontSize: 14.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final interactive = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: cardBody,
    );

    if (_floatCtrl == null) {
      return interactive;
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _floatCtrl!,
        child: interactive,
        builder: (_, child) {
          final t = _pingPongEaseInOut(_floatCtrl!.value + floatOffsetPhase);
          return Transform.translate(
            offset: Offset(0, -16.0 * t),
            child: child,
          );
        },
      ),
    );
  }
}
