import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/kalender_task_model.dart';

/// Repository for Calendar tasks backed by Laravel `/api/kalender`.
class KalenderRepository {
  const KalenderRepository(this._dio);

  final Dio _dio;

  Future<List<KalenderTaskModel>> fetchTasks() async {
    final res = await _dio.get<Map<String, dynamic>>('/kalender');
    final data = res.data?['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(KalenderTaskModel.fromJson)
        .toList(growable: false);
  }

  Future<KalenderTaskModel> createTask({
    required String title,
    required String date,
    String? time,
    String priority = 'medium',
    String? note,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/kalender',
      data: {
        'title': title,
        'date': date,
        'time': (time != null && time.trim().isNotEmpty) ? time.trim() : null,
        'priority': priority,
        'note': (note != null && note.trim().isNotEmpty) ? note.trim() : null,
      },
    );
    final raw = res.data?['data'];
    if (raw is Map<String, dynamic>) {
      return KalenderTaskModel.fromJson(raw);
    }
    return KalenderTaskModel(
      id: 0,
      userId: 0,
      title: title,
      date: date,
      time: time,
      priority: priority,
      note: note,
    );
  }

  Future<KalenderTaskModel> updateTask(
    int id, {
    required String title,
    required String date,
    String? time,
    String priority = 'medium',
    String? note,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/kalender/$id',
      data: {
        'title': title,
        'date': date,
        'time': (time != null && time.trim().isNotEmpty) ? time.trim() : null,
        'priority': priority,
        'note': (note != null && note.trim().isNotEmpty) ? note.trim() : null,
      },
    );
    final raw = res.data?['data'];
    if (raw is Map<String, dynamic>) {
      return KalenderTaskModel.fromJson(raw);
    }
    return KalenderTaskModel(
      id: id,
      userId: 0,
      title: title,
      date: date,
      time: time,
      priority: priority,
      note: note,
    );
  }

  Future<void> deleteTask(int id) async {
    await _dio.delete<void>('/kalender/$id');
  }
}

final kalenderRepositoryProvider = Provider<KalenderRepository>(
  (ref) => KalenderRepository(ref.watch(dioProvider)),
);
