import 'app_language.dart';

/// Centralized Indonesian & English strings ported from React `*Translations.js`,
/// `Navbar.jsx`, `Footer.jsx`, `ConfirmDialog.jsx`, `LoadingSpinner.jsx`, and
/// `Toast.jsx`.
class AppStrings {
  AppStrings._(this.lang);

  final AppLanguage lang;

  bool get isEn => lang == AppLanguage.en;

  static AppStrings of(AppLanguage lang) => AppStrings._(lang);

  // ---------- Common / Shared Widgets ----------
  String get loading => isEn ? 'Loading...' : 'Memuat...';
  String get checkingSession => isEn ? 'Checking session...' : 'Memeriksa sesi...';
  String get retry => isEn ? 'Try Again' : 'Coba Lagi';
  String get cancel => isEn ? 'Cancel' : 'Batal';
  String get close => isEn ? 'Close' : 'Tutup';
  String get save => isEn ? 'Save' : 'Simpan';
  String get saving => isEn ? 'Saving...' : 'Menyimpan...';
  String get confirm => isEn ? 'Confirm' : 'Konfirmasi';
  String get delete => isEn ? 'Delete' : 'Hapus';
  String get confirmDeleteTitle => isEn ? 'Confirm Delete' : 'Konfirmasi Hapus';
  String get confirmDeleteMessage => isEn
      ? 'Are you sure you want to delete this item?'
      : 'Apakah Anda yakin ingin menghapus data ini?';
  String get closeNotification => isEn ? 'Close notification' : 'Tutup notifikasi';
  String get emptyDefaultTitle => isEn ? 'No data yet' : 'Belum ada data';
  String get genericError => isEn ? 'Something went wrong.' : 'Terjadi kesalahan.';
  String get comingSoon => isEn ? 'Coming Soon' : 'Segera Hadir';
  String get backToDashboard => isEn ? 'Back to Dashboard' : 'Kembali ke Dashboard';

  // ---------- Placeholders (Calendar & Collaboration) ----------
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

  // ---------- Navigation ----------
  String get navDashboard => 'Dashboard';
  String get navCalendar => isEn ? 'Calendar' : 'Kalender';
  String get navCloud => 'Cloud';
  String get navCollaboration => isEn ? 'Collaboration' : 'Kolaborasi';
  String get navAdmin => isEn ? 'Admin Panel' : 'Panel Admin';
  String get navProfile => isEn ? 'Profile' : 'Profil';
  String get navLogout => isEn ? 'Log Out' : 'Keluar';

  // ---------- Notifications ----------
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

  // ---------- Footer ----------
  String get footerDesc => isEn
      ? 'A notes, task calendar, study cloud, and collaboration platform made for students.'
      : 'Platform catatan, jadwal tugas, penyimpanan materi, dan ruang kolaborasi untuk mahasiswa.';
  String get footerContactHeading => isEn ? 'Contact' : 'Kontak';
  String get footerFollowHeading => isEn ? 'Follow Us' : 'Ikuti Kami';
  String get footerMobileAppHeading => isEn ? 'Mobile App' : 'Aplikasi Mobile';
  String get footerComingSoonOn => isEn ? 'Coming soon on' : 'Segera hadir di';

  // ---------- Mascot Accessibility Labels ----------
  String notiAriaLabel(String expression) {
    if (isEn) {
      return switch (expression) {
        'semangat' => 'Noti mascot feeling excited',
        'bingung' => 'Noti mascot looking confused',
        'tidur' => 'Noti mascot sleeping',
        _ => 'Noti mascot smiling happily',
      };
    }
    return switch (expression) {
      'semangat' => 'Maskot Noti penuh semangat',
      'bingung' => 'Maskot Noti terlihat bingung',
      'tidur' => 'Maskot Noti sedang tidur',
      _ => 'Maskot Noti tersenyum senang',
    };
  }

  // ---------- Home / Landing ----------
  String get homeNavFeatures => isEn ? 'Features' : 'Fitur';
  String get homeNavSteps => isEn ? 'How It Works' : 'Cara Kerja';
  String get homeLoginBtn => isEn ? 'Sign In' : 'Masuk';
  String get homeRegisterBtn => isEn ? 'Sign Up' : 'Daftar';
  String get homeHeroBadge =>
      isEn ? '#1 Student Study Space' : 'Ruang Belajar Mahasiswa #1';
  String get homeHeroTitleBefore => isEn ? 'Make College' : 'Bikin Kuliah';
  String get homeHeroTitleHighlight => isEn ? 'Way More Fun' : 'Makin Seru';
  String get homeHeroTitleAfter =>
      isEn ? 'and Stress-Free.' : 'dan Gak Berantakan.';
  String get homeHeroSubtitle => isEn
      ? 'Smart Noted helps you organize tasks, study files, and group chats in one cheerful place. Focus on learning while Noti keeps track of your schedule!'
      : 'Smart Noted bantu kamu rapihin tugas, materi, dan diskusi kelompok dalam satu tempat yang asik. Fokus belajar, biar Noti yang jagain jadwalmu!';
  String get homeHeroCta =>
      isEn ? 'Get Started — Free!' : 'Mulai Sekarang — Gratis!';
  String get homeHeroSecondary =>
      isEn ? 'See how it works' : 'Lihat cara kerjanya';
  String get homeFloatDone => isEn ? 'Task Done!' : 'Tugas Beres!';
  String get homeFloatFile => isEn ? 'Notes.pdf' : 'Materi.pdf';
  String get homeFeaturesTitle =>
      isEn ? 'Everything You Need' : 'Semua yang Kamu Butuhin';
  String get homeFeaturesSubtitle => isEn
      ? 'Designed specially for students who want a calmer, tidier routine.'
      : 'Didesain khusus buat mahasiswa yang pengen hidup lebih teratur.';
  String get homeStepsTitle =>
      isEn ? 'No Hassle at All' : 'Gak Pakai Ribet';

  // ---------- Auth ----------
  String get loginTitle => isEn ? 'Welcome Back!' : 'Selamat Datang!';
  String get loginSubtitle => isEn
      ? 'Let\'s keep your study streak going with Noti.'
      : 'Yuk lanjutin progres belajarmu bareng Noti.';
  String get loginSwitchText =>
      isEn ? 'Don\'t have an account?' : 'Belum punya akun?';
  String get loginSwitchLabel => isEn ? 'Sign Up' : 'Daftar Sekarang';
  String get loginSubmit => isEn ? 'Sign In' : 'Masuk';
  String get registerTitle =>
      isEn ? 'Join Smart Noted!' : 'Ayo Bergabung!';
  String get registerSubtitle => isEn
      ? 'Create your account in seconds and organize your campus life.'
      : 'Buat akun dalam sekejap dan mulai atur kuliahmu.';
  String get registerSwitchText =>
      isEn ? 'Already have an account?' : 'Sudah punya akun?';
  String get registerSwitchLabel => isEn ? 'Sign In' : 'Masuk';
  String get registerSubmit => isEn ? 'Create Account' : 'Buat Akun';
  String get nameLabel => isEn ? 'Full Name' : 'Nama Lengkap';
  String get namePlaceholder => isEn ? 'Your full name' : 'Nama lengkap';
  String get emailLabel => 'Email';
  String get emailPlaceholder => isEn ? 'name@email.com' : 'nama@email.com';
  String get passwordLabel => 'Password';
  String get loginPasswordPlaceholder =>
      isEn ? 'Enter password' : 'Masukkan password';
  String get registerPasswordPlaceholder =>
      isEn ? 'Create a password' : 'Buat password';
  String get passwordHint =>
      isEn ? 'Minimum 8 characters.' : 'Minimal 8 karakter.';
  String get confirmPasswordLabel =>
      isEn ? 'Confirm Password' : 'Konfirmasi Password';
  String get confirmPasswordPlaceholder =>
      isEn ? 'Repeat password' : 'Ulangi password';
  String get processing => isEn ? 'Processing...' : 'Memproses...';

  // ---------- Dashboard ----------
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
