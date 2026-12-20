import '../app_language.dart';

/// Strings for the Profile page.
mixin ProfileTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get profileTitle => isEn ? 'Profile' : 'Profil';
  String get profileSubtitle => isEn
      ? 'Manage your identity, security, and account preferences.'
      : 'Kelola identitas, keamanan, dan preferensi akunmu.';
  String get profileDefaultName => isEn ? 'Student' : 'Mahasiswa';
  String get profileRoleStudent => isEn ? 'Student' : 'Mahasiswa';
  String get profileRoleAdmin => 'Admin';
  String get profileVerified => isEn ? 'Verified' : 'Terverifikasi';
  String get profileEditName => isEn ? 'Edit name' : 'Ubah nama';
  String get profileComingSoon => isEn ? 'Coming soon' : 'Segera hadir';

  String get profileSecurityTitle => isEn ? 'Security' : 'Keamanan';
  String get profileSecuritySubtitle => isEn
      ? 'Your account is protected by a password. Change it regularly to stay safe.'
      : 'Akunmu dilindungi password. Ganti secara berkala agar tetap aman.';
  String get profileChangePassword =>
      isEn ? 'Change password' : 'Ganti password';
  String get profileLogOut => isEn ? 'Log out' : 'Keluar dari akun';
  String get profileLogOutTitle => isEn ? 'Log Out' : 'Keluar dari Akun';
  String get profileLogOutMessage => isEn
      ? 'Are you sure you want to log out from Smart Noted?'
      : 'Apakah kamu yakin ingin keluar dari akun Smart Noted?';
  String get profileLogOutConfirm => isEn ? 'Log Out' : 'Keluar';

  String get profileNotifTitle => isEn ? 'Notifications' : 'Notifikasi';
  String get profileNotifSubtitle => isEn
      ? 'Choose the reminders you want to receive.'
      : 'Atur jenis pengingat yang ingin kamu terima.';
  String get profileNotifSaved => isEn ? 'Saved' : 'Tersimpan';
  String get profileNotifCalendarTitle =>
      isEn ? 'Calendar task reminders' : 'Pengingat tugas kalender';
  String get profileNotifCalendarDesc => isEn
      ? 'Receive reminders before due dates in Calendar.'
      : 'Terima pengingat sebelum tenggat tugas di Kalender.';
  String get profileNotifCollabTitle =>
      isEn ? 'Collaboration room invites' : 'Undangan ruang kolaborasi';
  String get profileNotifCollabDesc => isEn
      ? 'Get notified when invited to a study room.'
      : 'Terima pemberitahuan saat kamu diundang ke ruang diskusi.';

  String get profilePrivacyTitle => isEn ? 'Privacy' : 'Privasi';
  String get profilePrivacyDesc => isEn
      ? 'Your notes and files can only be accessed by you.'
      : 'Catatan dan file kamu hanya bisa diakses olehmu.';
  String get profileViewMyFiles => isEn ? 'View my files' : 'Lihat file saya';

  String get profileFooterTagline => isEn
      ? 'Smart Noted · Notes, tasks, and collaboration platform for students'
      : 'Smart Noted · Platform catatan, tugas, dan kolaborasi untuk mahasiswa';
}
