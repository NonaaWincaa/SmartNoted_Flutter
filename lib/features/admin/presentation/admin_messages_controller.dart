import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_exception.dart';
import '../data/admin_repository.dart';

class AdminMessagesState {
  final bool loading;
  final String error;
  final List<Map<String, dynamic>> items;
  final int page;
  final int lastPage;
  final int perPage;
  final int total;
  final int totalUsers;
  final int adminCount;
  final int userCount;
  final bool sending;

  int getEstimatedRecipients(String audience, List<String> selectedRoles, int selectedUsersCount) {
    if (audience == 'all') return totalUsers;
    if (audience == 'role') {
      var count = 0;
      if (selectedRoles.contains('user')) count += userCount;
      if (selectedRoles.contains('admin')) count += adminCount;
      return count;
    }
    return selectedUsersCount;
  }

  AdminMessagesState({
    this.loading = false,
    this.error = '',
    this.items = const [],
    this.page = 1,
    this.lastPage = 1,
    this.perPage = 10,
    this.total = 0,
    this.totalUsers = 0,
    this.adminCount = 0,
    this.userCount = 0,
    this.sending = false,
  });

  AdminMessagesState copyWith({
    bool? loading,
    String? error,
    List<Map<String, dynamic>>? items,
    int? page,
    int? lastPage,
    int? perPage,
    int? total,
    int? totalUsers,
    int? adminCount,
    int? userCount,
    bool? sending,
  }) {
    return AdminMessagesState(
      loading: loading ?? this.loading,
      error: error ?? this.error,
      items: items ?? this.items,
      page: page ?? this.page,
      lastPage: lastPage ?? this.lastPage,
      perPage: perPage ?? this.perPage,
      total: total ?? this.total,
      totalUsers: totalUsers ?? this.totalUsers,
      adminCount: adminCount ?? this.adminCount,
      userCount: userCount ?? this.userCount,
      sending: sending ?? this.sending,
    );
  }
}

class AdminMessagesController extends Notifier<AdminMessagesState> {
  @override
  AdminMessagesState build() {
    return AdminMessagesState();
  }

  AdminRepository get _repo => ref.read(adminRepositoryProvider);

  Future<void> loadHistory({int page = 1}) async {
    state = state.copyWith(loading: true, error: '');
    try {
      final data = await _repo.getAnnouncements(page: page);
      final meta = data['meta'] as Map<String, dynamic>? ?? const {};
      final summary = data['summary'] as Map<String, dynamic>? ?? const {};

      state = state.copyWith(
        items: (data['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        page: (meta['current_page'] as num?)?.toInt() ?? 1,
        lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
        perPage: (meta['per_page'] as num?)?.toInt() ?? 10,
        total: (meta['total'] as num?)?.toInt() ?? 0,
        totalUsers: (summary['total_users'] as num?)?.toInt() ?? 0,
        adminCount: (summary['admin_count'] as num?)?.toInt() ?? 0,
        userCount: (summary['user_count'] as num?)?.toInt() ?? 0,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: ApiException.messageOf(e),
        loading: false,
      );
    }
  }

  Future<void> sendMessage(Map<String, dynamic> data) async {
    state = state.copyWith(sending: true);
    try {
      await _repo.createAnnouncement(data);
      await loadHistory(page: 1);
    } finally {
      state = state.copyWith(sending: false);
    }
  }

  Future<void> revokeMessage(int id) async {
    await _repo.revokeAnnouncement(id);
    await loadHistory(page: state.page);
  }
}

final adminMessagesControllerProvider =
    NotifierProvider<AdminMessagesController, AdminMessagesState>(
  AdminMessagesController.new,
);
