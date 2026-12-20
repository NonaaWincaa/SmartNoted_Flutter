import 'package:flutter/foundation.dart';

/// Unified notification item covering backend `/api/notifications` records
/// and legacy system notices returned inside `/api/dashboard-summary`.
@immutable
class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.source,
    required this.kind,
    required this.level,
    required this.title,
    this.body = '',
    this.readAt,
    this.createdAt,
    this.legacyTime = '',
  });

  final String id;
  final String source; // 'backend' | 'system'
  final String kind; // 'pengumuman' | 'pemberitahuan' | 'saran' | 'system'
  final String level; // 'info' | 'penting'
  final String title;
  final String body;
  final String? readAt;
  final String? createdAt;
  final String legacyTime;

  bool get isUnread => readAt == null || readAt!.isEmpty;
  bool get isImportant => level == 'penting';
  bool get isSystem => source == 'system';

  factory AppNotificationItem.fromBackendJson(Map<String, dynamic> json) {
    return AppNotificationItem(
      id: json['id']?.toString() ?? '',
      source: 'backend',
      kind: json['kind']?.toString() ?? 'pengumuman',
      level: json['level']?.toString() ?? 'info',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  factory AppNotificationItem.fromSystemJson(Map<String, dynamic> json) {
    return AppNotificationItem(
      id: 'sys-${json['id']}',
      source: 'system',
      kind: 'system',
      level: 'info',
      title: json['text']?.toString() ?? '',
      legacyTime: json['time']?.toString() ?? '',
    );
  }

  AppNotificationItem copyWith({String? readAt}) {
    return AppNotificationItem(
      id: id,
      source: source,
      kind: kind,
      level: level,
      title: title,
      body: body,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
      legacyTime: legacyTime,
    );
  }
}
