# Progress Smart Noted Mobile

Dokumen ini mencatat status terbaru pengerjaan versi Flutter dari aplikasi Smart Noted agar sesi berikutnya bisa langsung melanjutkan tanpa mengulang dari awal.

---

## Ringkasan Status

### Selesai
- **Tahap 1 — Fondasi** (commit `ed5fc02`):
  - Tema, token warna & 6 palet halaman (`PagePalette`), typography (`Baloo 2`, `Plus Jakarta Sans`, `RemixIcon` v4.7.0 di-bundle).
  - Widget reusable (`AppButton`, `AppCard`, `AppBadge`, `AppBrand`, `AppTextField`, `ConfirmDialog`, `EmptyState`, `LoadingSpinner`, `PageBackground`, `Toast`).
  - Maskot vektor `NotiMascot` (4 ekspresi: `senang`, `semangat`, `bingung`, `tidur` + animasi).
  - Jaringan `Dio` dengan interceptor Bearer token, penanganan 401 (hapus token & arahkan ke landing), dan mapping error validasi 422.
  - Bahasa `id`/`en` via Riverpod + `SharedPreferences`.
  - Routing `go_router` dengan guard auth & role `admin`.
  - Placeholder `/calendar` dan `/collaboration` (`ComingSoonPage` dengan Noti ekspresi `tidur`).
  - Ringkasan lengkap di `docs/FONDASI.md`.

- **Tahap 2 — Halaman Utama, Auth, Dashboard, Navbar & Footer** (commit `852aaa6`):
  - Landing page (`home_page.dart`), panel auth samping `/?auth=login` & `/?auth=register` (`auth_drawer.dart`), dashboard (`dashboard_page.dart`), navbar + polling notifikasi + bottom nav mobile (`app_navbar.dart`, `notifications/`), footer (`app_footer.dart`), dan shell (`main_shell.dart`).

- **Tahap 3 — Profil, Cloud, dan Panel Admin 5 Tab**:
  - **Profil** (`lib/features/profile/presentation/profile_page.dart`):
    - Acuan: `Profile.jsx` & `profil.png`.
    - Refresh identitas dari `GET /api/user` (dengan cache user di `AuthController`).
    - Cover banner biru pastel dengan bentuk dekoratif, avatar ungu dengan border ganda, badge peran & terverifikasi (`UserModel.emailVerifiedAt`).
    - `Ubah nama` dan `Ganti password` ditampilkan nonaktif + label `"Segera hadir"` karena endpoint backend belum tersedia.
    - Tombol `Keluar dari akun` memakai `ConfirmDialog`.
    - Dua toggle preferensi notifikasi (`Pengingat tugas kalender`, `Undangan ruang kolaborasi`) disimpan lokal per user di `shared_preferences` (`ApiConstants.profileNotifPrefsKey`).
    - Kartu `Privasi` dengan tautan ke `/cloud`.
  - **Cloud** (`lib/features/cloud/domain/cloud_file_model.dart`, `lib/features/cloud/presentation/cloud_page.dart`):
    - Acuan: `Cloud.jsx`, `useCloudPins.js`, & `cloud.png`.
    - Header kuning hangat dengan meteran kapasitas `20 GB` (`storage.quota_bytes` dari backend).
    - Upload file via `file_picker` (`v13`, `POST /cloud` multipart `readAsBytes()`, batas `20 MB`).
    - Cari nama file, filter kategori (`Semua File`, `Gambar`, `Dokumen`, `Audio/Video`), dan ringkasan jumlah/ukuran.
    - Bagian `Disematkan` dan `Semua File`; pin disimpan lokal per user di `shared_preferences` (`ApiConstants.cloudPinsKey`), otomatis membersihkan ID yang sudah tidak ada.
    - Preview modal gambar/ikon dokumen (tanpa `pdfjs-dist`), unduh via `url_launcher`, ubah nama (`PUT /cloud/{id}`), hapus dengan `ConfirmDialog` (`DELETE /cloud/{id}`).
    - Tidak menyertakan `DELETE /cloud/reset` di UI sesuai aturan.
  - **Panel Admin 5 Tab** (`lib/features/admin/presentation/`):
    - `admin_dashboard_page.dart`: header `KONSOL ADMINISTRASI`, Noti semangat, pill `7 hari terakhir`, tombol `Muat ulang`, tab pill scrollable (`Ringkasan` + badge jumlah perhatian, `Pengguna`, `Konten`, `Pesan Admin`, `Log aktivitas`).
    - `admin_overview_tab.dart` (`admin-ringkasan.png`): 4 kartu KPI bergradien (`Pengguna aktif`, `Pengguna baru`, `Penyimpanan Cloud`, `Room aktif`), kartu `Perlu ditindaklanjuti` (navigasi langsung ke `Pengguna` berfilter / `Konten` subtab), dan `Penggunaan per fitur` dengan bar chart 7 hari terakhir.
    - `admin_users_tab.dart` (`admin-pengguna.png`): filter (`Semua`, `Admin`, `Cloud hampir penuh`, `Belum memulai`), pencarian debounced, kartu pengguna responsif (avatar, email, peran, terakhir aktif, bar pemakaian Cloud), dropdown ubah peran (`PUT /admin/users/{id}/role`) & tombol hapus (`DELETE /admin/users/{id}`) keduanya dengan `ConfirmDialog` (diri sendiri & admin terakhir terkunci), paginasi.
    - `admin_content_tab.dart` (`admin-konten.png`): subtab `Kalender`, `Cloud`, `Kolaborasi` (baca saja dari `GET /admin/content/{module}`), pencarian debounced, modal detail metadata tanpa membocorkan catatan tugas atau pesan chat, paginasi.
    - `admin_messages_tab.dart` (`admin-pesan.png`): form `Kirim Pesan Baru` (3 kartu jenis pesan, judul 0/120, isi 0/1000, tingkat `Info`/`Penting`, pemilih tanggal/waktu kedaluwarsa opsional, target `Semua pengguna`/`Berdasarkan peran`/`Pengguna tertentu` dengan pencarian user), pratinjau kartu notifikasi live, konfirmasi kirim (`POST /admin/announcements`), dan riwayat pesan dengan tombol `Tarik` (`PATCH /admin/announcements/{id}/revoke`) memakai `ConfirmDialog`.
    - `admin_logs_tab.dart` (`admin-log.png`): riwayat tindakan admin (`GET /admin/logs`) dalam kartu responsif dengan badge tindakan, transisi peran `old -> new`, dan paginasi.
  - **Routing & Pengujian**:
    - `/profile`, `/cloud`, `/admin` terhubung ke halaman penuh di `lib/core/routes/app_router.dart`.
    - `test/widget_test.dart` menguji Landing Page, Dashboard, Profil, Cloud, Panel Admin (beserta kartu KPI Overview), AuthDrawer login/register, dan ComingSoonPage pada `360x800`, `412x915`, dan `1280x800`.

### Tahap B — Refactor Struktur (tanpa mengubah tampilan, perilaku, rute, atau API)
- **Core (`327fcf8`)** (selesai): terjemahan dipecah ke `lib/core/l10n/translations/`, token tema dipusatkan, `stage1_preview_page.dart` dihapus (tidak dipakai router).
- **Notifications & Navbar (`b4815f7`)** (selesai): `NotificationsRepository` diekstrak ke `features/notifications/data/`, `app_navbar.dart` dipecah ke `shared/widgets/navbar/` (`app_navbar.dart` 221 baris, `navbar_menus.dart` 211, `notification_sheet.dart` 344, `app_bottom_nav.dart` 156).
- **Langkah 0 — Auth** (selesai):
  - `flutter analyze` bersih (0 issue) dari awal pemeriksaan.
  - `lib/features/auth/data/auth_repository.dart` (74 baris) menangani `POST /login`, `POST /register`, `GET /user`, `POST /logout`; `auth_controller.dart` memakai `authRepositoryProvider` (tidak memanggil `dioProvider` langsung).
  - `auth_drawer.dart` dipecah menjadi 189 baris dengan widget pecahan di `lib/features/auth/presentation/widgets/` (`login_form.dart` 187, `register_form.dart` 286, `auth_form_alert.dart` 48).
  - Warna literal (`authOverlayBackdrop`, `alertSuccessBg`, `alertErrorBg`) dan `AppShadows.authDrawerShadow` (`Offset(-10, 0), blurRadius: 30`) sama persis dengan commit `HEAD`.
  - Alur login/register/logout, penyimpanan token `flutter_secure_storage`, interceptor 401 di `api_client.dart`, dan error validasi 422 per field tetap utuh.

- **B1 — Panduan Fitur** (selesai): `docs/TEMPLATE_FITUR.md` dibuat dengan contoh `auth`, cara tambah rute/menu/l10n/API, panduan ganti placeholder `/calendar` & `/collaboration`, serta aturan desain versi mobile.
- **B2 — Profile** (selesai): `ProfileRepository` diekstrak ke `features/profile/data/profile_repository.dart`, terjemahan dipindah ke `core/l10n/translations/profile_translations.dart`, `profile_page.dart` dipecah (222 baris) dengan `widgets/profile_identity_card.dart` & `widgets/profile_settings_cards.dart`.
- **B2 — Dashboard** (selesai): `DashboardRepository` diekstrak ke `features/dashboard/data/dashboard_repository.dart`, terjemahan dilengkapi di `dashboard_translations.dart`, warna literal diganti ke `AppColors`, `dashboard_page.dart` dipecah dengan `widgets/dashboard_panel.dart`.
- **B2 — Home (Landing)** (selesai): terjemahan fitur & langkah dipindah ke `home_translations.dart`, warna kartu fitur memakai `AppColors`, `home_page.dart` (1296 baris) dipecah ke `widgets/home_hero.dart`, `widgets/home_feature_card.dart`, `widgets/home_steps_section.dart`, dan `widgets/home_sections.dart`.
- **B2 — Cloud** (selesai): `CloudRepository` diekstrak ke `features/cloud/data/cloud_repository.dart`, terjemahan ke `cloud_translations.dart`, warna ke `AppColors`, `cloud_page.dart` (1352 baris) dipecah ke `widgets/cloud_header_and_toolbar.dart`, `widgets/cloud_file_card.dart`, `widgets/cloud_file_style.dart`, dan `widgets/cloud_dialogs.dart`.

### Setengah Jadi
- **B2**: tersisa `admin` (tabs).
- **B3**: cek akhir, update contoh Cloud di `TEMPLATE_FITUR.md`, tree & 20 file terpanjang.

### Di Luar Lingkup (dikerjakan orang lain)
- Halaman **Kalender** (`/calendar`) dan **Kolaborasi** (`/collaboration`) tetap menampilkan placeholder `ComingSoonPage` dengan maskot Noti ekspresi `tidur`.

### Tahap A — Perbaikan Tampilan
- **A1 — Kotak Kosong (Empty State)** (selesai):
  - `lib/shared/widgets/empty_state.dart`: diubah menjadi latar putih solid (`AppColors.surface`) dengan border solid 2px `AppColors.line` (`#DDE5F5`), `_DashedBorderPainter` dihapus. Radius & padding tetap.
  - `lib/features/cloud/presentation/cloud_page.dart`: teks empty state disamakan dengan `cloudTranslations.js` React:
    - Kosong (belum ada file): `"Cloud-mu masih sepi nih"` / `"Your Cloud is quiet right now"` + deskripsi dari React, tanpa tombol `"Upload File Pertama"`.
    - Pencarian/filter kosong: `"Yah, file-nya gak ketemu"` / `"Hmm, no files found"` + deskripsi dari React (tombol `Reset Filter` tetap).
  - Tempat empty state lain (`dashboard_page.dart`, `app_navbar.dart` notifikasi, `admin_overview_tab.dart`, `admin_users_tab.dart`, `admin_content_tab.dart`, `admin_messages_tab.dart`, `admin_logs_tab.dart`) semuanya memakai `EmptyState` atau sudah berada di dalam permukaan putih solid.

- **A2 — Animasi 4 Kartu Fitur di Landing Page** (selesai):
  - Ditemukan di `Home.jsx`, `Home.module.css`, `Card.module.css`, dan `tokens.css`:
    1. **Scroll reveal (`IntersectionObserver`, `threshold: 0.05`, `rootMargin: 0px 0px -24px 0px`)**: default terlihat; elemen di bawah `92%` viewport disembunyikan sementara (`.revealInit`: `opacity: 0`, `translateY(18px)` untuk header; `opacity: 0` untuk kartu), lalu transisi `0.45s ease`. **Sudah ditiru** via `_FeatureScrollReveal`.
    2. **Idle float kartu (`@keyframes float`)**: `4s ease-in-out infinite`, `translateY(0 -> -16px -> 0)`, stagger fase negatif: biru `0s`, kuning `-2s`, mint `-1s`, ungu `-3s`. **Sudah ditiru** via `AnimationController` + `RepaintBoundary`.
    3. **Idle float & rotasi watermark Noti (`@keyframes floatNoti`)**: `6s ease-in-out infinite`, `translateY(0 -> -8px -> 0)` + `rotate(0deg -> 4deg -> 0deg)`, stagger fase negatif: biru `-0.5s`, kuning `-2s`, mint `-3.5s`, ungu `-5s`. **Sudah ditiru** via `AnimationController` + `RepaintBoundary`.
    4. **Rotasi lencana (`.featureTag`)**: `rotate(2deg)` statis. **Sudah ada** di Flutter.
    5. **Hover kartu (`Card.module.css .hoverable:hover` + `--transition: 200ms cubic-bezier(.2,.8,.2,1)`)**: naik `-4px` dengan bayangan keras `0 8px 0 #BDC9E1`. **Ditiru sebagai umpan balik tekan** (sentuh HP) via `GestureDetector` + `AnimatedContainer`.
    6. **`prefers-reduced-motion: reduce`**: **Sudah dihormati** lewat `MediaQuery.disableAnimationsOf(context)`.
  - Animasi lain di landing page yang dicatat (belum dikerjakan):
    - Hero `floatingCard1` & `floatingCard2` (`float 4s ease-in-out infinite`, delay `-2s` pada kartu kedua).
    - Scroll reveal pada bagian `stepsText` & `stepsMedia` (`scrollRefs[5]` dan `scrollRefs[6]`).
    - (Denyut titik hijau badge hero sudah ada di `_PulsingHeroBadgeWrapper`.)
- **A3 — Toast / Snackbar** (selesai):
  - `lib/core/theme/app_spacing.dart`: ditambahkan konstanta bersama `AppSpacing.bottomNavHeight = 66` (2px border + 6px pad atas + 52px tile + 6px pad bawah).
  - `lib/shared/widgets/app_navbar.dart`: `AppBottomNav` memakai `AppSpacing.bottomNavHeight` dan mendaftarkan status aktifnya ke `AppToastOverlay`.
  - `lib/shared/widgets/toast.dart`: posisi diubah ke pojok kanan bawah (margin 16px + safe area, dan tepat di atas bottom navigation saat tampil di HP), lebar maksimal `min(360, lebar layar - 32)`, teks maks 2 baris + ellipsis, padding ringkas, animasi masuk geser dari kanan + fade 200ms, keluar fade 200ms, durasi otomatis disamakan dengan `Toast.jsx` (`3500ms`), tumpukan maks 3 toast ke atas, area di luar kartu toast tidak menghalangi sentuhan. Variasi & warna tetap.
- **A4 — Hapus Semua Dashed Border** (selesai):
  - `lib/shared/widgets/empty_state.dart`: `_DashedBorderPainter` dihapus (pada A1) dan komentar dirapikan; diganti `BoxDecoration` putih solid (`AppColors.surface`) + border solid 2px `AppColors.line` (`#DDE5F5`).
  - `lib/features/cloud/presentation/cloud_page.dart`: area unggah Cloud sudah memakai `AppCard` solid (bukan dashed), border-nya disamakan menjadi `AppColors.line` (`#DDE5F5`, 2px) agar konsisten dengan aturan A4.
  - Tidak ada package border putus-putus di `pubspec.yaml` dan tidak ada pemisah putus-putus lain di kartu file Cloud maupun kartu Keamanan di Profil.
  - Garis bergelombang bawah teks `"Lihat cara kerjanya"` (`home_page.dart`) dan latar dot-grid (`page_background.dart`) tidak disentuh.
  - Hasil pencarian ulang `dash(?!board)|dotted|DottedBorder|dashPattern|PathMetric|extractPath|putus` di `lib/`, `test/`, dan `pubspec.yaml`: **0 hasil**.

---

## Keputusan Penting & Perbedaan Visual yang Dicatat

1. **Ikon `Konfirmasi Password` di Register**: `ri-lock-check-line` tidak ada di RemixIcon v4.7.0, diganti `RemixIcons.shieldCheckLine`.
2. **Ikon Panel Admin**: `ri-chat-3-line`, `ri-file-list-3-line`, `ri-user-follow-line`, dan `ri-user-add-line` belum ada di subset `app_icons.dart`, sehingga dipetakan ke ikon RemixIcon yang sudah ter-bundle (`chatSmile2Line`, `fileTextLine`, `userSmileLine`, `groupLine`).
3. **Highlight "Makin Seru" di Landing Page**: biru polos `#1D4ED8` sesuai `landing-page-smart-noted.png`.
4. **Profil — Ubah Nama & Ganti Password**: ditampilkan nonaktif dengan label `"Segera hadir"` sesuai instruksi (di web `Profile.jsx`, ubah nama masih berupa edit lokal tanpa endpoint backend).
5. **Cloud — Thumbnail PDF & Reset**: menggunakan ikon dokumen berwarna (tanpa `pdfjs-dist`) dan tanpa tombol `DELETE /cloud/reset`.
6. **Admin — Tabel ke Kartu Responsif**: tabel lebar pada tab `Pengguna`, `Konten`, `Riwayat Pesan`, dan `Log aktivitas` ditampilkan sebagai daftar kartu terstruktur agar rapi dan bebas overflow di layar HP `360px`/`412px`.
7. **Paket Baru**: menambahkan `file_picker: ^13.6.3` (upload file Android & web) dan `url_launcher: ^6.3.3` (unduh/buka tautan file).
8. **Verifikasi Server & Screenshot Chrome**:
   - Server Laravel di `http://127.0.0.1:8000` tidak aktif saat pengerjaan, sehingga pengujian live API (login, upload Cloud, aksi Admin) belum dijalankan.
   - Lingkungan CLI ini tidak dapat mengambil screenshot Chrome secara langsung; seluruh halaman sudah lolos `flutter analyze` dan widget test multi-resolusi (`360x800`, `412x915`, `1280x800`).
