import '../app_language.dart';

/// Shared UI strings ported from `ConfirmDialog.jsx`, `LoadingSpinner.jsx`,
/// `Toast.jsx`, and `EmptyState.jsx`.
mixin CommonTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get loading => isEn ? 'Loading...' : 'Memuat...';
  String get checkingSession => isEn ? 'Checking session...' : 'Memeriksa sesi...';
  String get retry => isEn ? 'Try Again' : 'Coba Lagi';
  String get cancel => isEn ? 'Cancel' : 'Batal';
  String get close => isEn ? 'Close' : 'Tutup';
  String get save => isEn ? 'Save' : 'Simpan';
  String get saving => isEn ? 'Saving...' : 'Menyimpan...';
  String get confirm => isEn ? 'Confirm' : 'Konfirmasi';
  String get delete => isEn ? 'Delete' : 'Hapus';
  String get confirmDeleteTitle => isEn ? 'Confirm Delete' : 'Konfirmasi Hapus';
  String get confirmDeleteMessage => isEn
      ? 'Are you sure you want to delete this item?'
      : 'Apakah Anda yakin ingin menghapus data ini?';
  String get closeNotification =>
      isEn ? 'Close notification' : 'Tutup notifikasi';
  String get emptyDefaultTitle => isEn ? 'No data yet' : 'Belum ada data';
  String get genericError => isEn ? 'Something went wrong.' : 'Terjadi kesalahan.';
  String get comingSoon => isEn ? 'Coming Soon' : 'Segera Hadir';
  String get backToDashboard =>
      isEn ? 'Back to Dashboard' : 'Kembali ke Dashboard';

  /// Accessibility labels for the Noti mascot.
  String notiAriaLabel(String expression) {
    if (isEn) {
      return switch (expression) {
        'semangat' => 'Noti mascot feeling excited',
        'bingung' => 'Noti mascot looking confused',
        'tidur' => 'Noti mascot sleeping',
        _ => 'Noti mascot smiling happily',
      };
    }
    return switch (expression) {
      'semangat' => 'Maskot Noti penuh semangat',
      'bingung' => 'Maskot Noti terlihat bingung',
      'tidur' => 'Maskot Noti sedang tidur',
      _ => 'Maskot Noti tersenyum senang',
    };
  }
}
