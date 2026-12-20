import 'package:flutter/foundation.dart';

import '../../../core/constants/api_constants.dart';

/// Model representing a file record returned by `/api/cloud`.
@immutable
class CloudFileModel {
  const CloudFileModel({
    required this.id,
    required this.title,
    required this.type,
    required this.sizeBytes,
    required this.sizeLabel,
    this.filePath,
    this.fileUrl,
    this.thumbnailUrl,
    this.mimeType,
    this.iconClass,
    this.createdAt,
  });

  final int id;
  final String title;
  final String type;
  final int sizeBytes;
  final String sizeLabel;
  final String? filePath;
  final String? fileUrl;
  final String? thumbnailUrl;
  final String? mimeType;
  final String? iconClass;
  final String? createdAt;

  static const _docExts = {'doc', 'docx', 'ppt', 'pptx', 'txt', 'rtf', 'odt'};
  static const _imgExts = {'jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp', 'svg'};
  static const _sheetExts = {'xls', 'xlsx', 'csv', 'ods'};
  static const _audioExts = {'mp3', 'wav', 'ogg', 'm4a', 'flac', 'aac'};
  static const _videoExts = {'mp4', 'webm', 'mov', 'avi', 'mkv'};

  String get extension {
    final t = type.trim().toLowerCase().replaceFirst(RegExp(r'^\.'), '');
    if (t.isNotEmpty && t != 'files' && t != 'all') return t;
    return _extractExt(title).isNotEmpty
        ? _extractExt(title)
        : _extractExt(filePath ?? fileUrl ?? '');
  }

  String get badgeLabel {
    final t = type.trim().toUpperCase();
    if (t.isNotEmpty && t != 'FILES' && t != 'ALL') return t;
    final ext = _extractExt(title);
    if (ext.isNotEmpty && ext.length <= 5) return ext.toUpperCase();
    return t.isNotEmpty ? t : 'FILE';
  }

  bool get isImage {
    final m = (mimeType ?? '').trim().toLowerCase();
    if (m.startsWith('image/')) return true;
    final ext = extension;
    return _imgExts.contains(ext) ||
        ext == 'image' ||
        ext == 'gambar' ||
        iconClass == 'icon-img';
  }

  bool get isPdf {
    final m = (mimeType ?? '').trim().toLowerCase();
    return m == 'application/pdf' || extension == 'pdf';
  }

  bool get isSpreadsheet => _sheetExts.contains(extension);

  bool get isAudio {
    final m = (mimeType ?? '').trim().toLowerCase();
    return m.startsWith('audio/') || _audioExts.contains(extension);
  }

  bool get isVideo {
    final m = (mimeType ?? '').trim().toLowerCase();
    return m.startsWith('video/') || _videoExts.contains(extension);
  }

  bool get isMedia => isAudio || isVideo;
  bool get isDocument => _docExts.contains(extension);

  String get resolvedUrl {
    if (fileUrl != null && fileUrl!.trim().isNotEmpty) {
      return ApiConstants.resolveFileUrl(fileUrl!);
    }
    if (filePath != null && filePath!.trim().isNotEmpty) {
      final clean = filePath!.trim().replaceFirst(RegExp(r'^/+'), '');
      return ApiConstants.resolveFileUrl('/storage/$clean');
    }
    return '';
  }

  String get resolvedThumbUrl {
    if (thumbnailUrl != null && thumbnailUrl!.trim().isNotEmpty) {
      return ApiConstants.resolveFileUrl(thumbnailUrl!);
    }
    return isImage ? resolvedUrl : '';
  }

  bool matchesFilter(String filter) {
    return switch (filter) {
      'IMAGE' => isImage,
      'MEDIA' => isMedia,
      'DOCUMENT' => !isImage && !isMedia,
      _ => true,
    };
  }

  factory CloudFileModel.fromJson(Map<String, dynamic> json) {
    return CloudFileModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? 'File',
      type: json['type']?.toString() ?? 'Files',
      sizeBytes: (json['size_bytes'] as num?)?.toInt() ?? 0,
      sizeLabel: json['size_label']?.toString() ?? '0 MB',
      filePath: json['file_path']?.toString(),
      fileUrl: json['file_url']?.toString(),
      thumbnailUrl: (json['thumbnail_url'] ?? json['thumb_url'])?.toString(),
      mimeType: (json['mime_type'] ?? json['mime'])?.toString(),
      iconClass: json['icon_class']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  static String _extractExt(String raw) {
    final clean = raw.split(RegExp(r'[?#]')).first.trim().toLowerCase();
    final idx = clean.lastIndexOf('.');
    if (idx == -1 || idx == clean.length - 1) return '';
    return clean.substring(idx + 1);
  }

  static String formatBytes(int bytes, {bool isEn = false}) {
    if (bytes <= 0) return '0 MB';
    final sep = isEn ? '.' : ',';
    String fmt(double val, int decimals) {
      final s = val.toStringAsFixed(decimals);
      return isEn ? s : s.replaceAll('.', sep);
    }

    const gb = 1024 * 1024 * 1024;
    const mb = 1024 * 1024;
    const kb = 1024;
    if (bytes >= gb) return '${fmt(bytes / gb, 2)} GB';
    if (bytes >= mb) return '${fmt(bytes / mb, 2)} MB';
    if (bytes >= kb) return '${fmt(bytes / kb, 0)} KB';
    return '$bytes B';
  }

  static String formatRelativeTime(String? iso, {bool isEn = false}) {
    if (iso == null || iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 5) return isEn ? 'Just now' : 'Baru saja';
    if (diff.inMinutes < 60) {
      return isEn ? '${diff.inMinutes}m ago' : '${diff.inMinutes} mnt lalu';
    }
    if (diff.inHours < 24) {
      return isEn ? '${diff.inHours}h ago' : '${diff.inHours} jam lalu';
    }
    if (diff.inDays == 1) return isEn ? 'Yesterday' : 'Kemarin';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
