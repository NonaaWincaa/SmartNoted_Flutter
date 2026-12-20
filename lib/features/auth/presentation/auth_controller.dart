import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/auth_storage.dart';
import '../domain/user_model.dart';

enum AuthStatus { initializing, unauthenticated, authenticated }

@immutable
class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.token,
  });

  final AuthStatus status;
  final UserModel? user;
  final String? token;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null && token != null;
  bool get isAdmin => isAuthenticated && user!.isAdmin;

  static const AuthState initializing =
      AuthState(status: AuthStatus.initializing);
  static const AuthState unauthenticated =
      AuthState(status: AuthStatus.unauthenticated);
}

/// Manages Laravel Sanctum session state and wires the Dio 401 handler.
/// Actual login/register UI forms will be implemented in Stage 2.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(() {
      ref.read(unauthorizedCallbackProvider.notifier).setHandler(() async {
        state = AuthState.unauthenticated;
      });
      _restoreSession();
    });
    return AuthState.initializing;
  }

  Future<void> _restoreSession() async {
    final storage = ref.read(authStorageProvider);
    final token = await storage.readToken();
    final cachedUser = storage.readCachedUser();

    if (token == null || cachedUser == null) {
      await storage.clearSession();
      state = AuthState.unauthenticated;
      return;
    }

    state = AuthState(
      status: AuthStatus.authenticated,
      token: token,
      user: cachedUser,
    );

    // Best-effort verification against GET /api/user mirroring ProtectedRoute.jsx.
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get<Map<String, dynamic>>('/user');
      final rawUser = response.data?['user'];
      if (rawUser is Map<String, dynamic>) {
        final fresh = UserModel.fromJson(rawUser);
        await storage.writeCachedUser(fresh);
        state = AuthState(
          status: AuthStatus.authenticated,
          token: token,
          user: fresh,
        );
      } else {
        await storage.clearSession();
        state = AuthState.unauthenticated;
      }
    } catch (_) {
      // 401 is already wiped by the Dio interceptor; offline keeps cached user
      // until the next verified request or manual retry.
    }
  }

  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    final storage = ref.read(authStorageProvider);
    await storage.writeToken(token);
    await storage.writeCachedUser(user);
    state = AuthState(
      status: AuthStatus.authenticated,
      token: token,
      user: user,
    );
  }

  Future<void> updateCachedUser(UserModel user) async {
    if (state.token == null) return;
    await ref.read(authStorageProvider).writeCachedUser(user);
    state = AuthState(
      status: AuthStatus.authenticated,
      token: state.token,
      user: user,
    );
  }

  Future<void> logout() async {
    try {
      await ref.read(dioProvider).post<dynamic>('/logout');
    } catch (_) {
      // Continue client-side sign-out even if token already expired.
    } finally {
      await ref.read(authStorageProvider).clearSession();
      state = AuthState.unauthenticated;
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
