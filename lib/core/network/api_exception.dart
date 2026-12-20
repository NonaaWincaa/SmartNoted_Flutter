import 'package:dio/dio.dart';

/// Centralized error model mapping Dio / Laravel Sanctum error responses
/// (matching `frontend/src/services/errors.js`).
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.isUnauthorized = false,
    this.isValidation = false,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;
  final bool isUnauthorized;
  final bool isValidation;
  final bool isNetworkError;

  /// Returns the first validation error for [field], if any.
  String? fieldError(String field) => fieldErrors[field];

  factory ApiException.fromDioException(
    DioException error, {
    String fallback = 'Terjadi kesalahan.',
  }) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    if (response == null) {
      final isTimeout = error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout;
      return ApiException(
        message: isTimeout
            ? 'Koneksi ke server melebihi batas waktu. Coba lagi.'
            : 'Tidak dapat terhubung ke server. Periksa koneksi internetmu.',
        isNetworkError: true,
      );
    }

    String message = fallback;
    final fieldErrors = <String, String>{};

    if (data is Map) {
      final rawMessage = data['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage.trim();
      }
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        rawErrors.forEach((key, val) {
          if (val is List && val.isNotEmpty) {
            fieldErrors[key.toString()] = val.first.toString();
          } else if (val != null) {
            fieldErrors[key.toString()] = val.toString();
          }
        });
      }
    } else if (error.message != null && error.message!.trim().isNotEmpty) {
      message = error.message!.trim();
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
      isUnauthorized: statusCode == 401,
      isValidation: statusCode == 422,
    );
  }

  static String messageOf(
    Object error, {
    String fallback = 'Terjadi kesalahan.',
  }) {
    if (error is ApiException) return error.message;
    if (error is DioException) {
      return ApiException.fromDioException(error, fallback: fallback).message;
    }
    return fallback;
  }

  static Map<String, String> fieldErrorsOf(Object error) {
    if (error is ApiException) return error.fieldErrors;
    if (error is DioException) {
      return ApiException.fromDioException(error).fieldErrors;
    }
    return const {};
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
