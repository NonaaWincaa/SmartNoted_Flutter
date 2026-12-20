import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../domain/notification_model.dart';

class NotificationsPageResult {
  const NotificationsPageResult({
    required this.items,
    required this.unreadCount,
    required this.currentPage,
    required this.lastPage,
  });

  final List<AppNotificationItem> items;
  final int unreadCount;
  final int currentPage;
  final int lastPage;
}

class MarkReadResult {
  const MarkReadResult({
    required this.readAt,
    required this.unreadCount,
  });

  final String readAt;
  final int? unreadCount;
}

/// API repository for `/api/notifications`.
class NotificationsRepository {
  const NotificationsRepository(this._dio);

  final Dio _dio;

  Future<NotificationsPageResult> fetchNotifications({int page = 1}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/notifications',
      queryParameters: {
        'page': page,
        'per_page': ApiConstants.notificationPerPage,
      },
    );
    final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
    final rawItems = data['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(AppNotificationItem.fromBackendJson)
        .toList(growable: false);

    final meta = data['meta'] as Map<String, dynamic>? ?? const {};
    return NotificationsPageResult(
      items: items,
      unreadCount: (data['unread_count'] as num?)?.toInt() ?? 0,
      currentPage: (meta['current_page'] as num?)?.toInt() ?? page,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
    );
  }

  Future<MarkReadResult> markRead(String notificationId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/notifications/$notificationId/read',
    );
    final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
    return MarkReadResult(
      readAt: data['read_at']?.toString() ?? DateTime.now().toIso8601String(),
      unreadCount: (data['unread_count'] as num?)?.toInt(),
    );
  }

  Future<void> markAllRead() async {
    await _dio.post<dynamic>('/notifications/read-all');
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(dioProvider)),
);
