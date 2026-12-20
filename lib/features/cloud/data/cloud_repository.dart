import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/prefs_storage.dart';
import '../domain/cloud_file_model.dart';

class CloudListResult {
  const CloudListResult({required this.files, this.quotaBytes});

  final List<CloudFileModel> files;
  final int? quotaBytes;
}

/// Repository for Cloud storage endpoints (`/cloud`) and local per-user pin
/// persistence (`useCloudPins.js`). Intentionally omits `DELETE /cloud/reset`.
class CloudRepository {
  const CloudRepository({
    required this._dio,
    required this._prefsStorage,
  });

  final Dio _dio;
  final PrefsStorage _prefsStorage;

  Future<CloudListResult> fetchFiles() async {
    final res = await _dio.get<Map<String, dynamic>>('/cloud');
    final rawList = res.data?['data'] as List<dynamic>? ?? const [];
    final files = rawList
        .whereType<Map<String, dynamic>>()
        .map(CloudFileModel.fromJson)
        .toList(growable: false);
    final storage = res.data?['storage'] as Map<String, dynamic>?;
    final quota = (storage?['quota_bytes'] as num?)?.toInt();
    return CloudListResult(
      files: files,
      quotaBytes: (quota != null && quota > 0) ? quota : null,
    );
  }

  Future<CloudFileModel?> uploadFile({
    required List<int> bytes,
    required String filename,
  }) async {
    final formData = FormData.fromMap({
      'title': filename,
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final res = await _dio.post<Map<String, dynamic>>(
      '/cloud',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    final created = res.data?['data'];
    if (created is Map<String, dynamic>) {
      return CloudFileModel.fromJson(created);
    }
    return null;
  }

  Future<CloudFileModel?> renameFile({
    required Object id,
    required String title,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/cloud/$id',
      data: {'title': title},
    );
    final updated = res.data?['data'];
    if (updated is Map<String, dynamic>) {
      return CloudFileModel.fromJson(updated);
    }
    return null;
  }

  Future<void> deleteFile(Object id) async {
    await _dio.delete<dynamic>('/cloud/$id');
  }

  List<String> readPinnedIds(Object? userId) {
    return _prefsStorage.getStringList(ApiConstants.cloudPinsKey(userId));
  }

  Future<void> writePinnedIds(Object? userId, List<String> ids) {
    return _prefsStorage.setStringList(ApiConstants.cloudPinsKey(userId), ids);
  }
}

final cloudRepositoryProvider = Provider<CloudRepository>(
  (ref) => CloudRepository(
    dio: ref.watch(dioProvider),
    prefsStorage: ref.watch(prefsStorageProvider),
  ),
);
