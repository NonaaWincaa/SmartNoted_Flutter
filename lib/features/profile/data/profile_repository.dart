import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/storage/prefs_storage.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_model.dart';

@immutable
class ProfileNotifPrefs {
  const ProfileNotifPrefs({
    this.calendarReminders = true,
    this.collabInvites = true,
  });

  final bool calendarReminders;
  final bool collabInvites;
}

/// Repository for profile identity refresh (`GET /api/user`) and per-user
/// local notification preferences stored in `shared_preferences`.
class ProfileRepository {
  const ProfileRepository({
    required this._authRepository,
    required this._prefsStorage,
  });

  final AuthRepository _authRepository;
  final PrefsStorage _prefsStorage;

  Future<UserModel?> fetchCurrentUser() => _authRepository.fetchCurrentUser();

  ProfileNotifPrefs readNotifPrefs(Object? userId) {
    final raw =
        _prefsStorage.getString(ApiConstants.profileNotifPrefsKey(userId));
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return ProfileNotifPrefs(
            calendarReminders: decoded['calendarReminders'] is bool
                ? decoded['calendarReminders'] as bool
                : true,
            collabInvites: decoded['collabInvites'] is bool
                ? decoded['collabInvites'] as bool
                : true,
          );
        }
      } catch (_) {
        // Fallback to defaults.
      }
    }
    return const ProfileNotifPrefs();
  }

  Future<void> writeNotifPrefs(Object? userId, ProfileNotifPrefs prefs) {
    return _prefsStorage.setString(
      ApiConstants.profileNotifPrefsKey(userId),
      jsonEncode({
        'calendarReminders': prefs.calendarReminders,
        'collabInvites': prefs.collabInvites,
      }),
    );
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(
    authRepository: ref.watch(authRepositoryProvider),
    prefsStorage: ref.watch(prefsStorageProvider),
  ),
);
