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
}
