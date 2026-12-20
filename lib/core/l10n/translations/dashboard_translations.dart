import '../app_language.dart';

/// Dashboard screen strings ported from `Dashboard.jsx`.
mixin DashboardTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get dashboardDefaultName => isEn ? 'Study Buddy' : 'Teman Belajar';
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
  String get dashboardSummaryError =>
      isEn ? 'Failed to load summary.' : 'Gagal memuat ringkasan.';
  String get dashboardCloudError =>
      isEn ? 'Failed to load files.' : 'Gagal memuat berkas.';
  String get dashboardTasksUnit => isEn ? 'tasks' : 'tugas';
  String get dashboardTasksFooter => isEn ? 'Manage Schedule' : 'Atur Jadwal';
  String get dashboardTasksEmpty => isEn
      ? 'No tasks yet. You\'re all caught up!'
      : 'Belum ada tugas. Aman, kamu lagi santai!';
  String dashboardTasksCountTitle(int count) => isEn
      ? '$count active task(s) recorded'
      : '$count tugas tercatat di jadwalmu';
  String get dashboardTasksCountSubtitle => isEn
      ? 'Detailed task view is coming soon on mobile.'
      : 'Detail daftar tugas segera hadir di versi mobile.';
  String get dashboardFilesUnit => isEn ? 'files' : 'berkas';
  String get dashboardFilesFooter => isEn ? 'Open Cloud' : 'Buka Cloud';
  String get dashboardFilesEmpty => isEn
      ? 'Your Cloud is empty. Start by uploading some notes!'
      : 'Cloud-mu masih kosong. Yuk isi pakai catatan kuliah!';
  String get dashboardRoomsUnit => isEn ? 'active rooms' : 'room aktif';
  String get dashboardRoomsFooter => isEn ? 'Find Rooms' : 'Cari Teman';
  String get dashboardRoomsEmpty => isEn
      ? 'No active rooms. Invite your friends to collaborate!'
      : 'Belum ada room diskusi. Ajak temanmu gabung yuk!';
  String dashboardRoomsCountTitle(int count) => isEn
      ? '$count study room(s) currently active'
      : '$count room diskusi sedang aktif';
  String get dashboardRoomsCountSubtitle => isEn
      ? 'Room chat screen is coming soon on mobile.'
      : 'Halaman ruang diskusi segera hadir di versi mobile.';
}
