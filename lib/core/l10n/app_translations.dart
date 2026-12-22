import 'app_language.dart';
import 'translations/admin_translations.dart';
import 'translations/auth_translations.dart';
import 'translations/calendar_translations.dart';
import 'translations/collaboration_translations.dart';
import 'translations/cloud_translations.dart';
import 'translations/common_translations.dart';
import 'translations/dashboard_translations.dart';
import 'translations/home_translations.dart';
import 'translations/nav_translations.dart';
import 'translations/notifications_translations.dart';
import 'translations/profile_translations.dart';

/// Centralized Indonesian & English strings composed from per-feature mixins
/// under `core/l10n/translations/`.
class AppStrings
    with
        CommonTranslations,
        NavTranslations,
        NotificationsTranslations,
        HomeTranslations,
        AuthTranslations,
        CalendarTranslations,
        CollaborationTranslations,
        DashboardTranslations,
        ProfileTranslations,
        CloudTranslations,
        AdminTranslations {
  AppStrings._(this.lang);

  @override
  final AppLanguage lang;

  static AppStrings of(AppLanguage lang) => AppStrings._(lang);
}
