import 'dart:async';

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
  });

  final int id;
  final String message;
  final AppToastType type;
}

/// Overlay toast manager mirroring `frontend/src/components/Toast.jsx`.
class ToastNotifier extends Notifier<List<AppToastEntry>> {
  int _counter = 0;

  @override
  List<AppToastEntry> build() => const [];

  void _show(String message, AppToastType type, Duration duration) {
    final id = ++_counter;
    state = [...state, AppToastEntry(id: id, message: message, type: type)];
    if (duration > Duration.zero) {
      Timer(duration, () => dismiss(id));
    }
  }

  void success(
    String message, {
    Duration duration = const Duration(milliseconds: 3500),
  }) =>
      _show(message, AppToastType.success, duration);

  void error(
    String message, {
    Duration duration = const Duration(milliseconds: 4000),
  }) =>
      _show(message, AppToastType.error, duration);

  void info(
    String message, {
    Duration duration = const Duration(milliseconds: 3500),
  }) =>
      _show(message, AppToastType.info, duration);

  void dismiss(int id) {
    state = state.where((entry) => entry.id != id).toList(growable: false);
  }
}

final toastProvider =
    NotifierProvider<ToastNotifier, List<AppToastEntry>>(ToastNotifier.new);

/// Wraps the root app child inside `MaterialApp.router(builder: ...)` so toasts
/// can float cleanly above routes and bottom navigation bars.
class AppToastOverlay extends ConsumerWidget {
  const AppToastOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toasts = ref.watch(toastProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Stack(
      children: [
        child,
        if (toasts.isNotEmpty)
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomInset + 20,
            child: IgnorePointer(
              ignoring: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final toast in toasts) ...[
                        _ToastBanner(
                          entry: toast,
                          onClose: () =>
                              ref.read(toastProvider.notifier).dismiss(toast.id),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ToastBanner extends StatelessWidget {
  const _ToastBanner({required this.entry, required this.onClose});

  final AppToastEntry entry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final (Color bg, IconData icon) = switch (entry.type) {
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

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: AppShadows.toastShadow,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.surface),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                entry.message,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.surface,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: onClose,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.surface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
