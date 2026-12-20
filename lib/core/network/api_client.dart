import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_constants.dart';
import '../storage/auth_storage.dart';
import 'api_exception.dart';

/// Callback fired on HTTP 401 for non-auth routes so [AuthController] can
/// wipe the session and redirect back to `/`.
typedef UnauthorizedHandler = Future<void> Function();

/// Provider holding a replaceable callback wired by [AuthController] to avoid
/// circular provider dependencies between Dio and auth state.
final unauthorizedCallbackProvider =
    NotifierProvider<_UnauthorizedCallbackNotifier, UnauthorizedHandler?>(
  _UnauthorizedCallbackNotifier.new,
);

class _UnauthorizedCallbackNotifier extends Notifier<UnauthorizedHandler?> {
  @override
  UnauthorizedHandler? build() => null;

  void setHandler(UnauthorizedHandler? handler) {
    state = handler;
  }
}

/// Configured [Dio] client mirroring `frontend/src/services/api.js`:
/// - Base URL: `ApiConstants.baseUrl` (`http://10.0.2.2:8000/api`)
/// - Attaches `Authorization: Bearer <token>` from `flutter_secure_storage`
/// - Clears token & triggers unauthorized handler on 401 (excluding `/login`
///   and `/register`)
/// - Exposes typed [ApiException] mapping for 422 validation errors and network
///   failures.
final dioProvider = Provider<Dio>((ref) {
  final authStorage = ref.watch(authStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await authStorage.readToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;
        final path = error.requestOptions.path;
        final isAuthAttempt =
            path.contains('/login') || path.contains('/register');

        if (statusCode == 401 && !isAuthAttempt) {
          await authStorage.clearSession();
          final onUnauthorized = ref.read(unauthorizedCallbackProvider);
          if (onUnauthorized != null) {
            await onUnauthorized();
          }
        }

        final mapped = ApiException.fromDioException(error);
        handler.reject(
          error.copyWith(error: mapped),
        );
      },
    ),
  );

  return dio;
});
