import '../app_language.dart';

mixin CollaborationTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get collabPlaceholderTitle =>
      isEn ? 'Study Rooms' : 'Ruang Kolaborasi';
  String get collabPlaceholderDesc => isEn
      ? 'Group discussions and room chats are coming soon to mobile. Check active room summaries right from your Dashboard!'
      : 'Fitur diskusi kelompok dan chat room akan segera hadir di versi mobile. Ringkasan room aktif tetap tampil di Dashboard!';
}
