import '../app_language.dart';

/// Admin panel copy ported from `AdminDashboard.jsx` and friends.
mixin AdminTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  // Tabs & General
  String get adminConsoleBadge => isEn ? 'ADMIN CONSOLE' : 'KONSOL ADMINISTRASI';
  String get adminPanelTitle => isEn ? 'Admin Panel' : 'Panel Admin';
  String get adminPanelDesc => isEn
      ? 'Monitor key usage stats, follow up on issues, and manage users.'
      : 'Pantau statistik penggunaan utama, tindak lanjut masalah, dan kelola pengguna.';
  String get adminRefresh => isEn ? 'Refresh' : 'Muat ulang';
  String get adminLast7Days => isEn ? 'Last 7 days' : '7 hari terakhir';
  String get adminTabOverview => isEn ? 'Overview' : 'Ringkasan';
  String get adminTabUsers => isEn ? 'Users' : 'Pengguna';
  String get adminTabContent => isEn ? 'Content' : 'Konten';
  String get adminTabMessages => isEn ? 'Admin Messages' : 'Pesan Admin';
  String get adminTabLogs => isEn ? 'Activity Log' : 'Log aktivitas';

  // Overview Tab
  String get adminLoadingOverview => isEn ? 'Loading overview...' : 'Memuat ringkasan...';
  String get adminFailedLoadOverview => isEn ? 'Failed to load admin overview.' : 'Gagal memuat ringkasan admin.';
  String get adminNoOverviewData => isEn ? 'No overview data' : 'Belum ada data ringkasan';
  String get adminNoOverviewDataDesc => isEn
      ? 'Statistics will appear once activity is recorded.'
      : 'Statistik akan tampil begitu ada aktivitas pengguna.';
  String get adminActiveUsers => isEn ? 'Active users' : 'Pengguna aktif';
  String adminOfTotalRegistered(String total) =>
      isEn ? 'of $total registered' : 'dari $total pengguna terdaftar';
  String get adminNewUsers => isEn ? 'New users' : 'Pengguna baru';
  String get adminVsLastWeek => isEn ? 'vs last week' : 'dibanding minggu lalu';
  String get adminCloudStorage => isEn ? 'Penyimpanan Cloud' : 'Penyimpanan Cloud';
  String adminUsersNearLimit(int count) =>
      isEn ? '$count users near limit' : '$count pengguna hampir penuh';
  String get adminActiveRooms => isEn ? 'Room aktif' : 'Room aktif';
  String adminOfTotalRooms(String total) =>
      isEn ? 'of $total rooms' : 'dari $total room';
  String adminNewRooms(int count) =>
      isEn ? '+$count new' : '+$count baru';
  String get adminNeedsAttention => isEn ? 'Needs attention' : 'Perlu ditindaklanjuti';
  String get adminNeedsAttentionDesc => isEn
      ? 'Accounts and storage requiring review'
      : 'Pemantauan akun dan kapasitas yang butuh perhatian';
  String get adminManageUsers => isEn ? 'Manage users ›' : 'Kelola pengguna ›';
  String get adminAllClear => isEn ? 'All clear!' : 'Semua aman!';
  String get adminAllClearDesc => isEn
      ? 'No urgent issues need attention right now.'
      : 'Tidak ada item yang perlu ditindaklanjuti saat ini.';
  String get adminUsageByFeature => isEn ? 'Usage by feature' : 'Penggunaan per fitur';
  String get adminUsageByFeatureDesc => isEn
      ? 'Daily activity over the last 7 days'
      : 'Aktivitas harian 7 hari terakhir';
  String get adminNoActivityYet => isEn ? 'No activity recorded yet.' : 'Belum ada aktivitas tercatat.';

  // Users Tab
  String get adminLoadingUsers => isEn ? 'Loading users...' : 'Memuat pengguna...';
  String get adminFailedLoadUsers => isEn ? 'Failed to load users.' : 'Gagal memuat daftar pengguna.';
  String get adminNoUsersFound => isEn ? 'No users found' : 'Pengguna tidak ditemukan';
  String get adminNoUsersFoundDesc => isEn
      ? 'Try adjusting the search or filter criteria.'
      : 'Coba ubah filter atau kata kunci pencarian.';
  String get adminResetFilter => isEn ? 'Reset Filter' : 'Reset Filter';
  String get adminFilterAll => isEn ? 'All' : 'Semua';
  String get adminFilterAdmin => 'Admin';
  String get adminFilterCloudNearFull => isEn ? 'Cloud near full' : 'Cloud hampir penuh';
  String get adminFilterNotStarted => isEn ? 'Not started' : 'Belum memulai';
  String get adminSearchUsersHint => isEn ? 'Search name or email...' : 'Cari nama atau email...';
  String get adminYouLabel => isEn ? 'You' : 'Anda';
  String get adminLastActiveLabel => isEn ? 'LAST ACTIVE' : 'TERAKHIR AKTIF';
  String get adminRoleLabel => isEn ? 'Role:' : 'Peran:';
  String get adminDelete => isEn ? 'Delete' : 'Hapus';
  String get adminChangeRoleTitle => isEn ? 'Change User Role' : 'Ubah Peran Pengguna';
  String adminChangeRoleConfirm(String name, String from, String to) => isEn
      ? 'Change role of "$name" from $from to $to?'
      : 'Ubah peran "$name" dari $from menjadi $to?';
  String get adminChangeRoleSubmit => isEn ? 'Change' : 'Ubah Peran';
  String adminRoleUpdated(String name, String role) => isEn
      ? 'Role updated for $name.'
      : 'Peran $name diperbarui ke $role.';
  String get adminFailedUpdateRole => isEn ? 'Failed to update role.' : 'Gagal memperbarui peran.';
  String get adminDeleteUserTitle => isEn ? 'Delete User' : 'Hapus Pengguna';
  String adminDeleteUserConfirm(String name) => isEn
      ? 'Are you sure you want to permanently delete "$name"?'
      : 'Yakin ingin menghapus akun "$name" secara permanen?';
  String adminUserDeleted(String name) => isEn ? '$name deleted.' : 'Pengguna $name berhasil dihapus.';
  String get adminFailedDeleteUser => isEn ? 'Failed to delete user.' : 'Gagal menghapus pengguna.';
  String get adminUsersItemLabel => isEn ? 'users' : 'pengguna';

  // Content Tab
  String get adminLoadingContent => isEn ? 'Loading content...' : 'Memuat konten...';
  String get adminFailedLoadContent => isEn ? 'Failed to load content.' : 'Gagal memuat daftar konten...';
  String get adminNoItemsFound => isEn ? 'No items found' : 'Tidak ada konten';
  String get adminTryAnotherSearch => isEn ? 'Try another search keyword.' : 'Coba gunakan kata kunci lain.';
  String get adminNoRecordsInModule => isEn ? 'No records in this module yet.' : 'Belum ada data di modul ini.';
  String adminTotalItems(int count) => isEn ? 'Total $count items (read-only)' : 'Total $count item (baca saja)';
  String get adminSearchContentHint => isEn ? 'Search content...' : 'Cari konten atau pemilik...';
  String get adminMetadataDetails => isEn ? 'Metadata Details' : 'Detail Metadata';
  String get adminPrivacyNote => isEn
      ? 'Privacy: task notes and chat messages are never displayed here.'
      : 'Privasi: isi catatan tugas dan pesan chat tidak ditampilkan di sini.';
  String get adminClose => isEn ? 'Close' : 'Tutup';
  String get adminTitleLabel => isEn ? 'Title' : 'Judul';
  String get adminOwnerLabel => isEn ? 'Owner' : 'Pemilik';
  String get adminPriorityLabel => isEn ? 'Priority' : 'Prioritas';
  String get adminScheduleLabel => isEn ? 'Schedule' : 'Jadwal';
  String get adminTypeLabel => isEn ? 'Type' : 'Jenis';
  String get adminSizeLabel => isEn ? 'Size' : 'Ukuran';
  String get adminRoomCodeLabel => isEn ? 'Room code' : 'Kode room';
  String get adminStatusLabel => isEn ? 'Status' : 'Status';
  String get adminMembersLabel => isEn ? 'Members' : 'Anggota';
  String get adminLastMessageLabel => isEn ? 'Last message' : 'Pesan terakhir';
  String get adminCreatedLabel => isEn ? 'Created' : 'Dibuat';
  String get adminPriorityHigh => isEn ? 'High' : 'Tinggi';
  String get adminPriorityLow => isEn ? 'Low' : 'Rendah';
  String get adminPriorityMedium => isEn ? 'Medium' : 'Sedang';
  String get adminStatusActive => isEn ? 'Active' : 'Aktif';
  String get adminStatusInactive => isEn ? 'Inactive' : 'Nonaktif';
  String get adminNoMessages => isEn ? 'No messages' : 'Belum ada pesan';

  // Messages Tab
  String get adminSendNewMessage => isEn ? 'Send New Message' : 'Kirim Pesan Baru';
  String get adminSendNewMessageDesc => isEn
      ? 'Sent one-way to user notification bells (plain text only).'
      : 'Pesan dikirim satu arah ke lonceng notifikasi pengguna (teks biasa tanpa HTML).';
  String get adminMessageTypeLabel => isEn ? 'Message type' : 'Jenis pesan';
  String get adminAnnouncementLabel => isEn ? 'Announcement' : 'Pengumuman';
  String get adminAnnouncementDesc => isEn
      ? 'General info, maintenance, or new features'
      : 'Info umum, jadwal maintenance, atau fitur baru';
  String get adminNoticeLabel => isEn ? 'Notice' : 'Pemberitahuan';
  String get adminNoticeDesc => isEn
      ? 'Important things users should note'
      : 'Hal yang perlu diperhatikan pengguna';
  String get adminTipsLabel => isEn ? 'Tips' : 'Saran / Tips';
  String get adminTipsDesc => isEn
      ? 'Study tips or how to use features'
      : 'Tips belajar atau cara memakai fitur';
  String adminTitleWithLength(int current) => isEn ? 'Message title ($current/120)' : 'Judul pesan ($current/120)';
  String get adminTitleHint => isEn ? 'e.g. Scheduled maintenance tonight' : 'Contoh: Jadwal pemeliharaan malam ini';
  String adminBodyWithLength(int current) => isEn ? 'Message body ($current/1000)' : 'Isi pesan ($current/1000)';
  String get adminBodyHint => isEn ? 'Write a short, clear message...' : 'Tulis pesan singkat dan jelas untuk pengguna...';
  String get adminBodyHelper => isEn
      ? 'Plain text only. HTML tags are stripped automatically.'
      : 'Hanya teks biasa. Tag HTML otomatis dihapus demi keamanan.';
  String get adminPriorityLevelLabel => isEn ? 'Priority level' : 'Tingkat pesan';
  String get adminImportantLabel => isEn ? 'Important' : 'Penting';
  String get adminExpiresLabel => isEn ? 'Expires (optional)' : 'Kedaluwarsa (opsional)';
  String get adminSetDate => isEn ? 'Set date' : 'Pilih waktu';
  String get adminTargetRecipientsLabel => isEn ? 'Target recipients' : 'Target penerima';
  String get adminAllUsersLabel => isEn ? 'All users' : 'Semua pengguna';
  String get adminByRoleLabel => isEn ? 'By role' : 'Berdasarkan peran';
  String get adminSpecificUsersLabel => isEn ? 'Specific users' : 'Pengguna tertentu';
  String get adminSearchUserHint => isEn ? 'Search user by name or email...' : 'Cari pengguna berdasarkan nama/email...';
  String adminEstimatedRecipients(int count) => isEn
      ? 'Estimated recipients: $count users'
      : 'Estimasi penerima: $count pengguna';
  String get adminSendMessageSubmit => isEn ? 'Send Message' : 'Kirim Pesan';
  String get adminNotificationPreviewTitle => isEn ? 'Notification Card Preview' : 'Pratinjau Kartu Notifikasi';
  String get adminNotificationPreviewDesc => isEn
      ? 'How the message looks inside the notification bell'
      : 'Tampilan pesan di lonceng notifikasi pengguna';
  String get adminMessageTitlePreview => isEn ? 'Message title appears here' : 'Judul pesan akan tampil di sini';
  String get adminMessageBodyPreview => isEn
      ? 'Your message body will appear inside this card.'
      : 'Isi pesan yang kamu tulis akan terlihat di kartu ini.';
  String get adminJustNow => isEn ? 'Just now' : 'Baru saja';
  String get adminMessageHistoryTitle => isEn ? 'Message History' : 'Riwayat Pesan';
  String get adminMessageHistoryDesc => isEn
      ? 'Sent announcements and read statistics'
      : 'Daftar pesan yang pernah dikirim admin';
  String adminTotalMessages(int count) => isEn ? 'Total $count' : 'Total $count pesan';
  String get adminLoadingHistory => isEn ? 'Loading history...' : 'Memuat riwayat...';
  String get adminFailedLoadHistory => isEn ? 'Failed to load messages.' : 'Gagal memuat riwayat pesan.';
  String get adminNoMessagesSentYet => isEn ? 'No messages sent yet' : 'Belum ada pesan terkirim';
  String get adminNoMessagesSentYetDesc => isEn
      ? 'Announcements you send will appear here.'
      : 'Pengumuman yang dikirim akan tampil di sini.';
  String adminReadStats(int read, int total) => isEn ? '$read/$total read' : '$read/$total dibaca';
  String get adminRevoke => isEn ? 'Revoke' : 'Tarik';
  String get adminRevokeConfirmTitle => isEn ? 'Revoke Message' : 'Tarik Kembali Pesan';
  String adminRevokeConfirmMsg(String title) => isEn
      ? 'Revoke "$title" so it disappears from user notifications?'
      : 'Tarik "$title" agar tidak lagi tampil di lonceng notifikasi pengguna?';
  String get adminMessageRevoked => isEn ? 'Message revoked.' : 'Pesan berhasil ditarik.';
  String get adminFailedRevokeMessage => isEn ? 'Failed to revoke message.' : 'Gagal menarik pesan.';
  String get adminSendConfirmTitle => isEn ? 'Send Admin Message' : 'Kirim Pesan Admin';
  String adminSendConfirmMsg(String title, int count) => isEn
      ? 'Send "$title" to $count user(s)?'
      : 'Kirim "$title" ke $count pengguna?';
  String get adminSendNow => isEn ? 'Send Now' : 'Kirim Sekarang';
  String adminMessageSent(int count) => isEn
      ? 'Message sent to $count user(s)!'
      : 'Pesan berhasil dikirim ke $count pengguna!';
  String get adminFailedSendMessage => isEn ? 'Failed to send message.' : 'Gagal mengirim pesan.';
  String get adminCompleteFormError => isEn
      ? 'Please complete title, message, and target recipients.'
      : 'Lengkapi judul, isi pesan, dan minimal satu target penerima.';
  String get adminExpiryInFutureError => isEn
      ? 'Expiry time must be in the future.'
      : 'Waktu kedaluwarsa harus di masa depan.';
  String get adminMessagesItemLabel => isEn ? 'messages' : 'pesan';

  // Logs Tab
  String get adminActionHistoryTitle => isEn ? 'Admin Action History' : 'Riwayat Tindakan Admin';
  String get adminActionHistoryDesc => isEn
      ? 'Audit log of role changes, deletions, and announcements'
      : 'Audit perubahan peran, penghapusan akun, dan pesan admin';
  String adminTotalRecords(int count) => isEn ? 'Total $count records' : 'Total $count catatan';
  String get adminLoadingLogs => isEn ? 'Loading logs...' : 'Memuat log...';
  String get adminFailedLoadLogs => isEn ? 'Failed to load activity logs.' : 'Gagal memuat log aktivitas.';
  String get adminNoLogsYet => isEn ? 'No logs yet' : 'Belum ada log aktivitas';
  String get adminNoLogsYetDesc => isEn
      ? 'Admin actions will be recorded automatically here.'
      : 'Tindakan admin akan tercatat otomatis di sini.';
  String adminByLabel(String name) => isEn ? 'By: $name' : 'Oleh: $name';
  String get adminActionUpdateRole => isEn ? 'Update role' : 'Ubah peran';
  String get adminActionDeleteUser => isEn ? 'Delete user' : 'Hapus pengguna';
  String get adminActionSendMessage => isEn ? 'Send message' : 'Kirim pesan';
  String get adminActionRevokeMessage => isEn ? 'Revoke message' : 'Tarik pesan';
  String get adminRecipientsLabel => isEn ? 'recipients' : 'penerima';
  String get adminLogsItemLabel => isEn ? 'records' : 'catatan';
}
