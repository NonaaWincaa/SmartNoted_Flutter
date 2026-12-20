import '../app_language.dart';

/// Navigation and footer labels ported from `Navbar.jsx` and `Footer.jsx`.
mixin NavTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get navDashboard => 'Dashboard';
  String get navCalendar => isEn ? 'Calendar' : 'Kalender';
  String get navCloud => 'Cloud';
  String get navCollaboration => isEn ? 'Collaboration' : 'Kolaborasi';
  String get navAdmin => isEn ? 'Admin Panel' : 'Panel Admin';
  String get navProfile => isEn ? 'Profile' : 'Profil';
  String get navLogout => isEn ? 'Log Out' : 'Keluar';

  String get footerDesc => isEn
      ? 'A notes, task calendar, study cloud, and collaboration platform made for students.'
      : 'Platform catatan, jadwal tugas, penyimpanan materi, dan ruang kolaborasi untuk mahasiswa.';
  String get footerContactHeading => isEn ? 'Contact' : 'Kontak';
  String get footerFollowHeading => isEn ? 'Follow Us' : 'Ikuti Kami';
  String get footerMobileAppHeading => isEn ? 'Mobile App' : 'Aplikasi Mobile';
  String get footerComingSoonOn => isEn ? 'Coming soon on' : 'Segera hadir di';
}
