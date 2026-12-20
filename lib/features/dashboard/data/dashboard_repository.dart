import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

/// Repository for dashboard summary counts (`GET /api/dashboard-summary`) and
/// recent Cloud file previews (`GET /api/cloud`).
class DashboardRepository {
  const DashboardRepository(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> fetchSummary() async {
    final res = await _dio.get<Map<String, dynamic>>('/dashboard-summary');
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> fetchCloudFiles() async {
    final res = await _dio.get<Map<String, dynamic>>('/cloud');
    return res.data ?? const {};
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(dioProvider)),
);
