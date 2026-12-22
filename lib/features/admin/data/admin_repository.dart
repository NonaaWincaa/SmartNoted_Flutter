import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.read(dioProvider));
});

class AdminRepository {
  final Dio _dio;

  AdminRepository(this._dio);

  Future<Map<String, dynamic>> getOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/admin/overview');
    return response.data?['data'] as Map<String, dynamic>? ?? const {};
  }

  Future<Map<String, dynamic>> getUsers({
    int page = 1,
    String? search,
    String? filter,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/admin/users',
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
        if (filter != null && filter != 'all') 'filter': filter,
      },
    );
    return response.data?['data'] as Map<String, dynamic>? ?? const {};
  }

  Future<void> updateUserRole(int userId, String role) async {
    await _dio.put<dynamic>('/admin/users/$userId/role', data: {'role': role});
  }

  Future<void> deleteUser(int userId) async {
    await _dio.delete<dynamic>('/admin/users/$userId');
  }

  Future<Map<String, dynamic>> getContent(String module, {int page = 1, String? search}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/admin/content/$module',
      queryParameters: {
        'page': page,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return response.data?['data'] as Map<String, dynamic>? ?? const {};
  }

  Future<Map<String, dynamic>> getAnnouncements({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>('/admin/announcements', queryParameters: {'page': page});
    return response.data?['data'] as Map<String, dynamic>? ?? const {};
  }

  Future<void> createAnnouncement(Map<String, dynamic> data) async {
    await _dio.post<dynamic>('/admin/announcements', data: data);
  }

  Future<void> revokeAnnouncement(int id) async {
    await _dio.patch<dynamic>('/admin/announcements/$id/revoke');
  }

  Future<Map<String, dynamic>> getLogs({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>('/admin/logs', queryParameters: {'page': page});
    return response.data?['data'] as Map<String, dynamic>? ?? const {};
  }
}
