import 'package:flutter/foundation.dart';

/// User representation returned by Laravel Sanctum (`/api/login`, `/api/user`,
/// `/api/dashboard-summary`).
@immutable
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'user',
    this.createdAt,
    this.emailVerifiedAt,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final String? createdAt;
  final String? emailVerifiedAt;

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isEmailVerified =>
      emailVerifiedAt != null && emailVerifiedAt!.isNotEmpty;

  String get displayName {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map(
          (w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
        );
    return parts.isEmpty ? name : parts.join(' ');
  }

  String get initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'SN';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;
    final rawRole = json['role']?.toString().trim();
    return UserModel(
      id: id,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: (rawRole == null || rawRole.isEmpty) ? 'user' : rawRole,
      createdAt: json['created_at']?.toString(),
      emailVerifiedAt: json['email_verified_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        if (createdAt != null) 'created_at': createdAt,
        if (emailVerifiedAt != null) 'email_verified_at': emailVerifiedAt,
      };

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? createdAt,
    String? emailVerifiedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
    );
  }
}
