/// Task model mirroring `Modules\Kalender\Models\KalenderTask` from Laravel.
class KalenderTaskModel {
  const KalenderTaskModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.date,
    this.time,
    this.priority = 'medium',
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int userId;
  final String title;
  final String date;
  final String? time;
  final String priority;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DateTime? get parsedDate {
    final trimmed = date.trim();
    if (trimmed.isEmpty) return null;
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return DateTime(iso.year, iso.month, iso.day);
    return null;
  }

  bool get isToday {
    final d = parsedDate;
    if (d == null) return false;
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  bool get isOverdue {
    final d = parsedDate;
    if (d == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return d.isBefore(today);
  }

  factory KalenderTaskModel.fromJson(Map<String, dynamic> json) {
    return KalenderTaskModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      time: json['time']?.toString(),
      priority: _normalizePriority(json['priority']?.toString()),
      note: json['note']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'title': title,
      'date': date,
      if (time != null && time!.trim().isNotEmpty) 'time': time!.trim(),
      'priority': priority,
      if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
    };
  }

  static String _normalizePriority(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'low':
        return 'low';
      case 'high':
        return 'high';
      default:
        return 'medium';
    }
  }

  static String formatIsoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String formatDisplayDate(String raw, {required bool isEn}) {
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    const monthsId = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = (isEn ? monthsEn : monthsId)[parsed.month - 1];
    return '${parsed.day} $m ${parsed.year}';
  }
}
