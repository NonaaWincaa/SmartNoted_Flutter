import '../app_language.dart';

/// Placeholder copy for features maintained separately (Calendar, Collaboration).
mixin PlaceholderTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get calendarPlaceholderTitle =>
      isEn ? 'Task Calendar' : 'Kalender Tugas';
  String get calendarPlaceholderDesc => isEn
      ? 'This feature is currently being polished for mobile. Meanwhile, you can still monitor today\'s missions from your Dashboard!'
      : 'Halaman ini sedang disiapkan untuk versi mobile. Sementara itu, kamu tetap bisa memantau Misi Hari Ini dari Dashboard!';
  String get collabPlaceholderTitle =>
      isEn ? 'Study Rooms' : 'Ruang Kolaborasi';
  String get collabPlaceholderDesc => isEn
      ? 'Group discussions and room chats are coming soon to mobile. Check active room summaries right from your Dashboard!'
      : 'Fitur diskusi kelompok dan chat room akan segera hadir di versi mobile. Ringkasan room aktif tetap tampil di Dashboard!';
}
