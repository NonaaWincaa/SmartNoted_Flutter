import '../app_language.dart';

/// Landing page copy ported from `Home.jsx`.
mixin HomeTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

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
  String get homeStepsTitle => isEn ? 'No Hassle at All' : 'Gak Pakai Ribet';

  String get homeFeature1Tag => isEn ? 'Schedule' : 'Jadwal';
  String get homeFeature1Title => isEn ? 'Task Calendar' : 'Kalender Tugas';
  String get homeFeature1Text => isEn
      ? 'Track every deadline in one clean monthly view. Never miss a submission again!'
      : 'Catat deadline kuliahmu dan lihat semua tugas dalam satu pandangan rapi. Gak ada lagi tugas yang terlewat!';
  String get homeFeature2Tag => isEn ? 'Storage' : 'Arsip';
  String get homeFeature2Title => isEn ? 'Material Cloud' : 'Cloud Materi';
  String get homeFeature2Text => isEn
      ? 'Keep PDF modules, whiteboard photos, and key handouts safe. Find files in seconds!'
      : 'Simpan modul PDF, foto papan tulis, sampai catatan penting. Cari file jadi secepat kilat!';
  String get homeFeature3Tag => isEn ? 'Teamwork' : 'Bareng Teman';
  String get homeFeature3Title => isEn ? 'Study Rooms' : 'Ruang Kolaborasi';
  String get homeFeature3Text => isEn
      ? 'Make group projects fun. Share a room code, chat live, and finish missions together.'
      : 'Kerja kelompok makin seru. Bagikan kode room, diskusi di chat, dan selesaikan misi bareng teman.';
  String get homeFeature4Tag => isEn ? 'Coming Soon' : 'Segera Hadir';
  String get homeFeature4Title => isEn ? 'Smart Notes' : 'Catatan Pintar';
  String get homeFeature4Text => isEn
      ? 'Write lecture notes in a simple editor. Pin, tag, and link straight to your Cloud files.'
      : 'Tulis materi kuliah dengan editor simpel. Bisa di-pin, dikasih tag, dan terhubung langsung ke file Cloud-mu.';

  String get homeStep1Title => isEn ? 'Create an Account' : 'Buat Akun';
  String get homeStep1Text => isEn
      ? 'Takes just 30 seconds. Noti is ready to welcome you!'
      : 'Cuma butuh 30 detik. Noti siap nyambut kamu!';
  String get homeStep2Title =>
      isEn ? 'Add Your Study Data' : 'Input Data Kuliah';
  String get homeStep2Text => isEn
      ? 'Drop in your deadlines and scattered lecture files.'
      : 'Masukin jadwal tugas dan materi yang numpuk di galeri.';
  String get homeStep3Title =>
      isEn ? 'Enjoy Your Progress' : 'Nikmati Progresmu';
  String get homeStep3Text => isEn
      ? 'Keep everything tidy from your dashboard with total peace of mind!'
      : 'Pantau semua dari dashboard dan kelola kuliahmu dengan lebih tenang!';
}
