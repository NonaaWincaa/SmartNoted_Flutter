import 'package:flutter/foundation.dart';

/// Centralized API and storage configuration for Smart Noted mobile.
class ApiConstants {
  ApiConstants._();

  static const String _envApiOrigin = String.fromEnvironment('API_ORIGIN');

  /// Android emulator maps host loopback `127.0.0.1` to `10.0.2.2`.
  /// Web and desktop platforms use `127.0.0.1` directly.
  /// Override with `--dart-define=API_ORIGIN=http://...` when testing on a
  /// real device (LAN IP) or production domain.
  static String get apiOrigin {
    if (_envApiOrigin.isNotEmpty) return _envApiOrigin;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return 'http://127.0.0.1:8000';
    }
    return 'http://10.0.2.2:8000';
  }

  /// Base URL for all Laravel Sanctum API endpoints.
  static String get baseUrl => '$apiOrigin/api';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 25);
  static const Duration sendTimeout = Duration(seconds: 60);

  /// Upload limit enforced by Cloud module (20 MB per file).
  static const int maxUploadSizeBytes = 20 * 1024 * 1024;
  static const int maxUploadSizeMb = 20;

  /// Notification polling interval matching `Navbar.jsx` (60s).
  static const Duration notificationPollInterval = Duration(seconds: 60);
  static const int notificationPerPage = 10;

  // Storage keys
  static const String secureTokenKey = 'token';
  static const String userCacheKey = 'user';
  static const String langKey = 'lang';
  static const String langManualKey = 'lang_manual';

  /// Matches `Navbar.jsx`: `sn:system-notif-seen:<userId>`
  static String systemNotifSeenKey(Object? userId) =>
      'sn:system-notif-seen:${userId ?? 'anon'}';

  /// Matches `useCloudPins.js` concept (per-user local pin list).
  static String cloudPinsKey(Object? userId) =>
      'sn:cloud-pins:${userId ?? 'anon'}';

  /// Matches `Profile.jsx` notification preference keys (per-user local).
  static String profileNotifPrefsKey(Object? userId) =>
      'sn:profile-notif-prefs:${userId ?? 'anon'}';

  /// Rewrites localhost / 127.0.0.1 URLs returned by Laravel into [apiOrigin]
  /// so media/file downloads work from the Android emulator.
  static String resolveFileUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('/')) return '$apiOrigin$trimmed';

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return '$apiOrigin/$trimmed';

    if (uri.host == '127.0.0.1' || uri.host == 'localhost') {
      final originUri = Uri.parse(apiOrigin);
      return uri
          .replace(
            scheme: originUri.scheme,
            host: originUri.host,
            port: originUri.hasPort ? originUri.port : null,
          )
          .toString();
    }
    return trimmed;
  }
}
