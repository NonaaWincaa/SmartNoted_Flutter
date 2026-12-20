import '../app_language.dart';

/// Notification center strings ported from `Navbar.jsx` notification panel.
mixin NotificationsTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get notifHeading => isEn ? 'Notifications' : 'Notifikasi';
  String get notifMarkAll =>
      isEn ? 'Mark all as read' : 'Tandai semua dibaca';
  String get notifMarkingAll => isEn ? 'Updating...' : 'Menandai...';
  String get notifEmptyTitle =>
      isEn ? 'No notifications yet' : 'Belum ada notifikasi';
  String get notifEmptyDesc => isEn
      ? 'Admin messages and system alerts will show up here.'
      : 'Semua pesan dari admin dan info sistem akan muncul di sini.';
  String get notifLoadMore => isEn ? 'Load more' : 'Muat lagi';
  String get notifLoading =>
      isEn ? 'Loading notifications...' : 'Memuat notifikasi...';
  String get notifLoadError =>
      isEn ? 'Failed to load notifications.' : 'Gagal memuat notifikasi.';
  String get notifImportant => isEn ? 'Important' : 'Penting';
  String notifTypeLabel(String kind) => switch (kind) {
        'pengumuman' => isEn ? 'Announcement' : 'Pengumuman',
        'pemberitahuan' => isEn ? 'Notice' : 'Pemberitahuan',
        'saran' => isEn ? 'Tips' : 'Saran / Tips',
        _ => isEn ? 'System' : 'Sistem',
      };
}
