import '../app_language.dart';

/// Dashboard screen strings ported from `Dashboard.jsx`.
mixin DashboardTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get dashboardDefaultName =>
      isEn ? 'Study Buddy' : 'Teman Belajar';
  String dashboardGreeting(String name) =>
      isEn ? 'Hello, $name!' : 'Halo, $name!';
  String get dashboardSubtitle => isEn
      ? 'Happy studying, Noti is here to help!'
      : 'Semangat belajarnya ya, Noti siap nemenin kamu!';
  String get dashboardTasksTitle =>
      isEn ? 'Today\'s Missions' : 'Misi Hari Ini';
  String get dashboardFilesTitle => isEn ? 'Cloud Storage' : 'Cloud Materi';
  String get dashboardRoomsTitle => isEn ? 'Study Rooms' : 'Ruang Diskusi';
  String get dashboardLoading => isEn
      ? 'Wait a sec, Noti is fetching your data...'
      : 'Bentar ya, Noti lagi nyiapin data...';
  String get dashboardLoadError => isEn
      ? 'Oops, couldn\'t load the data. Please check your connection!'
      : 'Aduh, datanya gak muncul. Coba cek internetmu dulu ya!';
}
