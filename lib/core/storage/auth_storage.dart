import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/domain/user_model.dart';
import '../constants/api_constants.dart';
import 'prefs_storage.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

/// Stores the Sanctum Bearer token in [FlutterSecureStorage] and caches the
/// non-sensitive user summary in [PrefsStorage] so cold start can resolve
/// route guards quickly before verifying `/api/user`.
class AuthStorage {
  AuthStorage(this._secure, this._prefs);

  final FlutterSecureStorage _secure;
  final PrefsStorage _prefs;

  Future<String?> readToken() async {
    final token = await _secure.read(key: ApiConstants.secureTokenKey);
    if (token == null || token.trim().isEmpty) return null;
    return token.trim();
  }

  Future<void> writeToken(String token) async {
    await _secure.write(
      key: ApiConstants.secureTokenKey,
      value: token.trim(),
    );
  }

  UserModel? readCachedUser() {
    final raw = _prefs.getString(ApiConstants.userCacheKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserModel.fromJson(decoded);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeCachedUser(UserModel user) async {
    await _prefs.setString(
      ApiConstants.userCacheKey,
      jsonEncode(user.toJson()),
    );
  }

  Future<void> clearSession() async {
    await _secure.delete(key: ApiConstants.secureTokenKey);
    await _prefs.remove(ApiConstants.userCacheKey);
  }
}

final authStorageProvider = Provider<AuthStorage>((ref) {
  return AuthStorage(
    ref.watch(secureStorageProvider),
    ref.watch(prefsStorageProvider),
  );
});
