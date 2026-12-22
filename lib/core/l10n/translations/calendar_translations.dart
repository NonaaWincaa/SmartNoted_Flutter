import '../app_language.dart';

mixin CalendarTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get calendarPlaceholderTitle =>
      isEn ? 'Task Calendar' : 'Kalender Tugas';
  String get calendarPlaceholderDesc => isEn
      ? 'This feature is currently being polished for mobile. Meanwhile, you can still monitor today\'s missions from your Dashboard!'
      : 'Halaman ini sedang disiapkan untuk versi mobile. Sementara itu, kamu tetap bisa memantau Misi Hari Ini dari Dashboard!';
}
