import '../app_language.dart';

/// Strings for the Cloud storage feature ported from `cloudTranslations.js`.
mixin CloudTranslations {
  AppLanguage get lang;
  bool get isEn => lang == AppLanguage.en;

  String get cloudBadge => isEn ? 'Storage Space' : 'Ruang Penyimpanan';
  String get cloudTitle => 'Cloud';
  String get cloudSubtitle => isEn
      ? 'Save modules, note photos, and all your study materials here.'
      : 'Simpan modul, foto catatan, dan semua materi kuliahmu di sini.';
  String get cloudStorageUsed =>
      isEn ? 'Storage Used' : 'Kapasitas Terpakai';
  String get cloudQuotaCritical => isEn
      ? 'Almost full! Remove unused files.'
      : 'Hampir penuh! Hapus file yang sudah tidak dipakai.';
  String get cloudQuotaWarm => isEn
      ? 'Storage is getting warm.'
      : 'Penyimpanan mulai terisi cukup banyak.';
  String get cloudQuotaPlenty => isEn
      ? 'Plenty of room for new study materials!'
      : 'Masih banyak ruang buat materi baru!';

  String get cloudUploadTitleIdle =>
      isEn ? 'Tap to Upload a File' : 'Klik atau Pilih File di Sini';
  String get cloudUploadTitleBusy =>
      isEn ? 'Uploading file...' : 'Mengunggah file...';
  String cloudUploadHint(int maxMb) => isEn
      ? 'Maximum file size $maxMb MB per upload.'
      : 'Maksimal ukuran file $maxMb MB per unggahan.';
  String get cloudChooseFile => isEn ? 'Choose File' : 'Pilih File';
  String get cloudUploading => isEn ? 'Uploading...' : 'Mengunggah...';
  String cloudMaxSizeError(int maxMb) => isEn
      ? 'Maximum file size is $maxMb MB.'
      : 'Ukuran file maksimal $maxMb MB.';
  String cloudUploadSuccess(String name) => isEn
      ? '"$name" uploaded successfully!'
      : '"$name" berhasil diunggah!';
  String get cloudUploadFailed =>
      isEn ? 'Upload failed.' : 'Gagal mengunggah file.';
  String get cloudLoadFailed =>
      isEn ? 'Failed to load Cloud files.' : 'Gagal memuat daftar file Cloud.';

  String get cloudSearchHint =>
      isEn ? 'Search file name...' : 'Cari nama file...';
  String cloudSummaryCount(int count, String bytes) =>
      isEn ? '$count files · $bytes' : '$count file disimpan · $bytes';
  String get cloudFilterAll => isEn ? 'All Files' : 'Semua File';
  String get cloudFilterImage => isEn ? 'Images' : 'Gambar';
  String get cloudFilterDoc => isEn ? 'Documents' : 'Dokumen';
  String get cloudFilterMedia => 'Audio/Video';

  String get cloudSectionPinned => isEn ? 'Pinned' : 'Disematkan';
  String get cloudSectionAll => isEn ? 'All Files' : 'Semua File';
  String get cloudGetBtn => isEn ? 'Get' : 'Unduh';
  String get cloudDownloadBtn => isEn ? 'Download' : 'Unduh';
  String get cloudPreviewHint => isEn
      ? 'Tap Download to view this file'
      : 'Tekan Unduh untuk membuka file ini';
  String get cloudUrlUnavailable =>
      isEn ? 'File URL is unavailable.' : 'Tautan file tidak tersedia.';
  String get cloudOpenLinkFailed =>
      isEn ? 'Could not open file link.' : 'Gagal membuka tautan file.';

  String cloudPinnedMsg(String title) =>
      isEn ? 'Pinned "$title"' : '"$title" disematkan';
  String cloudUnpinnedMsg(String title) =>
      isEn ? 'Unpinned "$title"' : '"$title" dilepas dari sematan';

  String get cloudRenameTitle => isEn ? 'Rename File' : 'Ubah Nama File';
  String get cloudRenameLabel => isEn ? 'File name' : 'Nama file';
  String get cloudRenameHint =>
      isEn ? 'Enter new file name' : 'Masukkan nama file baru';
  String get cloudRenameSuccess =>
      isEn ? 'File renamed.' : 'Nama file berhasil diperbarui.';
  String get cloudRenameFailed =>
      isEn ? 'Failed to rename file.' : 'Gagal memperbarui nama file.';

  String get cloudDeleteTitle => isEn ? 'Delete File' : 'Hapus File';
  String cloudDeleteMessage(String title) => isEn
      ? 'Are you sure you want to delete "$title"? This action cannot be undone.'
      : 'Yakin ingin menghapus "$title"? File yang dihapus tidak dapat dikembalikan.';
  String get cloudDeleteConfirm => isEn ? 'Delete' : 'Hapus';
  String get cloudDeleteSuccess =>
      isEn ? 'File deleted.' : 'File berhasil dihapus.';
  String get cloudDeleteFailed =>
      isEn ? 'Failed to delete file.' : 'Gagal menghapus file.';

  String get cloudEmptyTitle => isEn
      ? 'Your Cloud is quiet right now'
      : 'Cloud-mu masih sepi nih';
  String get cloudEmptyDesc => isEn
      ? 'Upload your first lecture note, PDF, or whiteboard photo to keep it safe here.'
      : 'Unggah catatan kuliah, PDF, atau foto papan tulis pertamamu biar tersimpan rapi di sini.';
  String get cloudSearchEmptyTitle =>
      isEn ? 'Hmm, no files found' : 'Yah, file-nya gak ketemu';
  String get cloudSearchEmptyDesc => isEn
      ? 'Try a different search keyword or switch the file type filter.'
      : 'Coba ganti kata kunci pencarian atau pilih filter tipe file lainnya ya.';
  String get cloudResetFilter => isEn ? 'Reset Filter' : 'Reset Filter';
}
