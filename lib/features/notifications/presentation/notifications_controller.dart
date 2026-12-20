import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/prefs_storage.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/notifications_repository.dart';
import '../domain/notification_model.dart';

@immutable
class NotificationsState {
  const NotificationsState({
    this.backendItems = const [],
    this.systemItems = const [],
    this.seenSystemIds = const [],
    this.apiUnreadCount = 0,
    this.currentPage = 1,
    this.lastPage = 1,
    this.loading = false,
    this.loadingMore = false,
    this.markingAll = false,
    this.error = '',
  });

  final List<AppNotificationItem> backendItems;
  final List<AppNotificationItem> systemItems;
  final List<String> seenSystemIds;
  final int apiUnreadCount;
  final int currentPage;
  final int lastPage;
  final bool loading;
  final bool loadingMore;
  final bool markingAll;
  final String error;

  bool get hasMore => currentPage < lastPage;

  int get unseenSystemCount =>
      systemItems.where((e) => !seenSystemIds.contains(e.id)).length;

  int get totalUnreadCount => apiUnreadCount + unseenSystemCount;

  List<AppNotificationItem> get mergedItems {
    final sys = systemItems
        .map(
          (item) => seenSystemIds.contains(item.id)
              ? item.copyWith(readAt: 'seen')
              : item,
        )
        .toList(growable: false);
    return [...backendItems, ...sys];
  }

  NotificationsState copyWith({
    List<AppNotificationItem>? backendItems,
    List<AppNotificationItem>? systemItems,
    List<String>? seenSystemIds,
    int? apiUnreadCount,
    int? currentPage,
    int? lastPage,
    bool? loading,
    bool? loadingMore,
    bool? markingAll,
    String? error,
  }) {
    return NotificationsState(
      backendItems: backendItems ?? this.backendItems,
      systemItems: systemItems ?? this.systemItems,
      seenSystemIds: seenSystemIds ?? this.seenSystemIds,
      apiUnreadCount: apiUnreadCount ?? this.apiUnreadCount,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      markingAll: markingAll ?? this.markingAll,
      error: error ?? this.error,
    );
  }
}

/// Polls `/api/notifications` every 60 seconds while authenticated, matching
/// `frontend/src/components/Navbar.jsx`.
class NotificationsController extends Notifier<NotificationsState> {
  Timer? _pollTimer;

  @override
  NotificationsState build() {
    ref.onDispose(() => _pollTimer?.cancel());

    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated) {
      _pollTimer?.cancel();
      return const NotificationsState();
    }

    final userId = auth.user?.id;
    final seenIds = ref
        .read(prefsStorageProvider)
        .getStringList(ApiConstants.systemNotifSeenKey(userId));

    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      ApiConstants.notificationPollInterval,
      (_) => fetch(page: 1, silent: true),
    );

    Future.microtask(() => fetch(page: 1, silent: true));

    return NotificationsState(seenSystemIds: seenIds);
  }

  void setSystemNotifications(List<AppNotificationItem> items) {
    state = state.copyWith(systemItems: items);
  }

  Future<void> fetch({
    int page = 1,
    bool append = false,
    bool silent = false,
  }) async {
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;

    if (append) {
      state = state.copyWith(loadingMore: true, error: '');
    } else if (!silent) {
      state = state.copyWith(loading: true, error: '');
    }

    try {
      final result = await ref
          .read(notificationsRepositoryProvider)
          .fetchNotifications(page: page);

      state = state.copyWith(
        backendItems:
            append ? [...state.backendItems, ...result.items] : result.items,
        apiUnreadCount: result.unreadCount,
        currentPage: result.currentPage,
        lastPage: result.lastPage,
        loading: false,
        loadingMore: false,
        error: '',
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        loadingMore: false,
        error: silent ? '' : ApiException.messageOf(e),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore) return;
    await fetch(page: state.currentPage + 1, append: true);
  }

  Future<void> markRead(AppNotificationItem item) async {
    if (item.isSystem) {
      if (state.seenSystemIds.contains(item.id)) return;
      final nextIds = [...state.seenSystemIds, item.id];
      final userId = ref.read(authControllerProvider).user?.id;
      await ref
          .read(prefsStorageProvider)
          .setStringList(ApiConstants.systemNotifSeenKey(userId), nextIds);
      state = state.copyWith(seenSystemIds: nextIds);
      return;
    }

    if (!item.isUnread) return;

    try {
      final result =
          await ref.read(notificationsRepositoryProvider).markRead(item.id);
      final unread =
          result.unreadCount ?? (state.apiUnreadCount - 1).clamp(0, 999999);

      state = state.copyWith(
        backendItems: state.backendItems
            .map((n) => n.id == item.id ? n.copyWith(readAt: result.readAt) : n)
            .toList(growable: false),
        apiUnreadCount: unread,
      );
    } catch (_) {
      // Leave unread state unchanged when request fails.
    }
  }

  Future<void> markAllRead() async {
    if (state.markingAll || state.totalUnreadCount == 0) return;
    state = state.copyWith(markingAll: true);
    try {
      if (state.apiUnreadCount > 0) {
        await ref.read(notificationsRepositoryProvider).markAllRead();
        final nowIso = DateTime.now().toIso8601String();
        state = state.copyWith(
          backendItems: state.backendItems
              .map((n) => n.isUnread ? n.copyWith(readAt: nowIso) : n)
              .toList(growable: false),
          apiUnreadCount: 0,
        );
      }

      if (state.systemItems.isNotEmpty) {
        final merged = {
          ...state.seenSystemIds,
          ...state.systemItems.map((e) => e.id),
        }.toList(growable: false);
        final userId = ref.read(authControllerProvider).user?.id;
        await ref
            .read(prefsStorageProvider)
            .setStringList(ApiConstants.systemNotifSeenKey(userId), merged);
        state = state.copyWith(seenSystemIds: merged);
      }
    } catch (_) {
      // Allow retry.
    } finally {
      state = state.copyWith(markingAll: false);
    }
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsController, NotificationsState>(
  NotificationsController.new,
);
