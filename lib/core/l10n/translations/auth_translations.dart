import '../app_language.dart';

/// Login & registration drawer copy ported from `authTranslations.js`.
mixin AuthTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get loginTitle => isEn ? 'Welcome Back!' : 'Selamat Datang!';
  String get loginSubtitle => isEn
      ? 'Let\'s keep your study streak going with Noti.'
      : 'Yuk lanjutin progres belajarmu bareng Noti.';
  String get loginSwitchText =>
      isEn ? 'Don\'t have an account?' : 'Belum punya akun?';
  String get loginSwitchLabel => isEn ? 'Sign Up' : 'Daftar Sekarang';
  String get loginSubmit => isEn ? 'Sign In' : 'Masuk';
  String get registerTitle => isEn ? 'Join Smart Noted!' : 'Ayo Bergabung!';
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
}
