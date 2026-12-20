import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

enum AppToastType { success, error, info }

class AppToastEntry {
  const AppToastEntry({
    required this.id,
    required this.message,
    required this.type,
    this.dismissing = false,
  });

  final int id;
  final String message;
  final AppToastType type;
  final bool dismissing;

  AppToastEntry copyWith({bool? dismissing}) => AppToastEntry(
        id: id,
        message: message,
        type: type,
        dismissing: dismissing ?? this.dismissing,
      );
}

/// Overlay toast manager mirroring `frontend/src/components/Toast.jsx`
/// with a mobile-friendly bottom-right stack capped at 3 visible items.
class ToastNotifier extends Notifier<List<AppToastEntry>> {
  static const int maxVisible = 3;
  static const Duration defaultDuration = Duration(milliseconds: 3500);
  static const Duration exitDuration = AppMotion.normal;

  int _counter = 0;
  final Map<int, Timer> _autoTimers = {};
  final Map<int, Timer> _removeTimers = {};

  @override
  List<AppToastEntry> build() {
    ref.onDispose(() {
      for (final t in _autoTimers.values) {
        t.cancel();
      }
      for (final t in _removeTimers.values) {
        t.cancel();
      }
      _autoTimers.clear();
      _removeTimers.clear();
    });
    return const [];
  }

  void _show(String message, AppToastType type, Duration duration) {
    final id = ++_counter;
    final active = state.where((e) => !e.dismissing).toList();
    final trimmedActive = active.length >= maxVisible
        ? active.sublist(active.length - (maxVisible - 1))
        : active;
    final droppedIds = active
        .where((e) => !trimmedActive.contains(e))
        .map((e) => e.id)
        .toSet();
    for (final droppedId in droppedIds) {
      _autoTimers.remove(droppedId)?.cancel();
      _removeTimers.remove(droppedId)?.cancel();
    }

    final kept = state.where((e) => !droppedIds.contains(e.id)).toList();
    state = [
      ...kept,
      AppToastEntry(id: id, message: message, type: type),
    ];

    if (duration > Duration.zero) {
      _autoTimers[id] = Timer(duration, () => dismiss(id));
    }
  }

  void success(String message, {Duration duration = defaultDuration}) =>
      _show(message, AppToastType.success, duration);

  void error(String message, {Duration duration = defaultDuration}) =>
      _show(message, AppToastType.error, duration);

  void info(String message, {Duration duration = defaultDuration}) =>
      _show(message, AppToastType.info, duration);

  void dismiss(int id) {
    _autoTimers.remove(id)?.cancel();
    final idx = state.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    if (state[idx].dismissing) return;

    state = [
      for (final entry in state)
        if (entry.id == id) entry.copyWith(dismissing: true) else entry,
    ];

    _removeTimers[id] = Timer(exitDuration, () {
      _removeTimers.remove(id);
      state = state.where((entry) => entry.id != id).toList(growable: false);
    });
  }
}

final toastProvider =
    NotifierProvider<ToastNotifier, List<AppToastEntry>>(ToastNotifier.new);

/// Wraps the root app child inside `MaterialApp.router(builder: ...)` so toasts
/// float at the bottom-right corner — directly above `AppBottomNav` on mobile
/// — without blocking touches outside the toast cards.
class AppToastOverlay extends ConsumerWidget {
  const AppToastOverlay({super.key, required this.child});

  final Widget child;

  static int _bottomNavCount = 0;
  static final ValueNotifier<bool> _bottomNavActive = ValueNotifier<bool>(false);

  static void registerBottomNav() {
    _bottomNavCount++;
    _syncBottomNavState();
  }

  static void unregisterBottomNav() {
    if (_bottomNavCount > 0) _bottomNavCount--;
    _syncBottomNavState();
  }

  static void _syncBottomNavState() {
    final next = _bottomNavCount > 0;
    if (_bottomNavActive.value == next) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final latest = _bottomNavCount > 0;
      if (_bottomNavActive.value != latest) {
        _bottomNavActive.value = latest;
      }
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toasts = ref.watch(toastProvider);
    final mq = MediaQuery.of(context);
    final bottomInset = mq.padding.bottom;
    final maxWidth = math.min(360.0, mq.size.width - 32.0);

    return Stack(
      children: [
        child,
        if (toasts.isNotEmpty)
          ValueListenableBuilder<bool>(
            valueListenable: _bottomNavActive,
            builder: (context, hasBottomNav, _) {
              final bottomOffset = bottomInset +
                  (hasBottomNav ? AppSpacing.bottomNavHeight : 0.0) +
                  16.0;
              return Positioned(
                right: 16,
                bottom: bottomOffset,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (int i = 0; i < toasts.length; i++) ...[
                        _ToastBanner(
                          key: ValueKey(toasts[i].id),
                          entry: toasts[i],
                          onClose: () => ref
                              .read(toastProvider.notifier)
                              .dismiss(toasts[i].id),
                        ),
                        if (i < toasts.length - 1) const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ToastBanner extends StatefulWidget {
  const _ToastBanner({
    super.key,
    required this.entry,
    required this.onClose,
  });

  final AppToastEntry entry;
  final VoidCallback onClose;

  @override
  State<_ToastBanner> createState() => _ToastBannerState();
}

class _ToastBannerState extends State<_ToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final Animation<double> _enterFade;
  late final Animation<Offset> _enterSlide;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    );
    _enterFade = CurvedAnimation(
      parent: _enterCtrl,
      curve: AppMotion.easeOutSnappy,
    );
    _enterSlide = Tween<Offset>(
      begin: const Offset(0.28, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _enterCtrl,
      curve: AppMotion.easeOutSnappy,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _enterCtrl.value = 1.0;
    } else if (!_enterCtrl.isAnimating && _enterCtrl.value == 0.0) {
      _enterCtrl.forward();
    }
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final (Color bg, IconData icon) = switch (widget.entry.type) {
      AppToastType.success => (
          AppColors.toastSuccess,
          RemixIcons.checkboxCircleLine,
        ),
      AppToastType.error => (
          AppColors.toastError,
          RemixIcons.errorWarningLine,
        ),
      AppToastType.info => (
          AppColors.toastInfo,
          RemixIcons.informationLine,
        ),
    };

    final card = Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: AppShadows.toastShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.surface),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                widget.entry.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.surface,
                  fontSize: 13.5,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: widget.onClose,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: AppColors.surface,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final exitFade = AnimatedOpacity(
      opacity: widget.entry.dismissing ? 0.0 : 1.0,
      duration: reduce ? Duration.zero : ToastNotifier.exitDuration,
      curve: Curves.easeOut,
      child: card,
    );

    return FadeTransition(
      opacity: _enterFade,
      child: SlideTransition(
        position: _enterSlide,
        child: IgnorePointer(
          ignoring: widget.entry.dismissing,
          child: exitFade,
        ),
      ),
    );
  }
}
