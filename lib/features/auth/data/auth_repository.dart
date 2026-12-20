import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/user_model.dart';

class LoginResult {
  const LoginResult({required this.token, required this.user});

  final String token;
  final UserModel user;
}

/// API repository for Sanctum authentication endpoints (`/login`, `/register`,
/// `/user`, `/logout`).
class AuthRepository {
  const AuthRepository(this._dio);

  final Dio _dio;

  Future<LoginResult?> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/login',
      data: {
        'email': email,
        'password': password,
      },
    );
    final token = res.data?['token']?.toString();
    final rawUser = res.data?['user'];
    if (token == null || token.isEmpty || rawUser is! Map<String, dynamic>) {
      return null;
    }
    return LoginResult(token: token, user: UserModel.fromJson(rawUser));
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    return res.data?['message']?.toString();
  }

  Future<UserModel?> fetchCurrentUser() async {
    final res = await _dio.get<Map<String, dynamic>>('/user');
    final rawUser = res.data?['user'];
    if (rawUser is Map<String, dynamic>) {
      return UserModel.fromJson(rawUser);
    }
    return null;
  }

  Future<void> logout() async {
    await _dio.post<dynamic>('/logout');
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
