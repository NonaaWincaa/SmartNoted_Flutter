import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_constants.dart';
import '../storage/prefs_storage.dart';

/// Active UI language matching `useLang.js` (`'id' | 'en'`, default `'id'`).
enum AppLanguage {
  id('id', 'Bahasa Indonesia', 'ID'),
  en('en', 'English', 'EN');

  const AppLanguage(this.code, this.label, this.shortCode);

  final String code;
  final String label;
  final String shortCode;
}

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    final prefs = ref.watch(prefsStorageProvider);
    final manual = prefs.getString(ApiConstants.langManualKey);
    if (manual != '1') {
      return AppLanguage.id;
    }
    return prefs.getString(ApiConstants.langKey) == 'en'
        ? AppLanguage.en
        : AppLanguage.id;
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    final prefs = ref.read(prefsStorageProvider);
    await prefs.setString(ApiConstants.langKey, language.code);
    await prefs.setString(ApiConstants.langManualKey, '1');
  }

  Future<void> toggle() {
    return setLanguage(
      state == AppLanguage.id ? AppLanguage.en : AppLanguage.id,
    );
  }
}

final languageProvider =
    NotifierProvider<LanguageNotifier, AppLanguage>(LanguageNotifier.new);
