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

- **Tahap 2 — Halaman Utama, Auth, Dashboard, Navbar & Footer**:
  - **Landing page** (`lib/features/dashboard/presentation/home_page.dart`):
    - Port dari `Home.jsx` & `Home.module.css`, patokan visual `landing-page-smart-noted.png`.
    - Responsif: tampilan vertikal mobile (`< 900px`, aman di `360px` & `412px`) dan layout desktop (`>= 900px`: nav `Fitur`/`Cara Kerja`, hero 2 kolom, grid fitur asimetris 7/5 & 5/7, steps 2 kolom).
    - Badge hero dengan titik hijau berdenyut (menghormati `disableAnimations`), highlight judul biru bersih, chip melayang (`Tugas Beres!`, `Materi.pdf`), 4 kartu fitur dengan stripe atas & watermark Noti, langkah 1–3, dan `AppFooter`.
    - Tidak memanggil `/api/home-summary` (sama seperti `Home.jsx` yang membaca terjemahan lokal).
  - **Login & Register** (`lib/features/auth/presentation/auth_drawer.dart`):
    - Panel samping geser di atas landing page (`/?auth=login` dan `/?auth=register`) dengan latar buram (`BackdropFilter` blur `2px`), tombol tutup 3D, dukungan tombol `Esc`, animasi masuk/keluar/ganti mode.
    - Noti ekspresi `senang` di header, toggle lihat/sembunyikan password, `autofillHints`, penanganan error 422 per field (termasuk pemetaan error `"konfirmasi password"` dari Laravel ke field `password_confirmation` seperti `Register.jsx`), serta validasi & penghapusan error langsung saat mengetik.
    - Setelah register berhasil (tidak ada token dari backend), otomatis beralih ke form login dengan email terisi & banner pesan sukses.
  - **Dashboard** (`lib/features/dashboard/presentation/dashboard_page.dart`):
    - Port dari `Dashboard.jsx` & `Dashboard.module.css`, patokan visual `dashboard.png`.
    - Banner sapaan biru muda dengan Noti ekspresi `senang`.
    - 3 panel (`Misi Hari Ini` biru, `Cloud Materi` kuning dengan teks navy, `Ruang Diskusi` mint) dengan jumlah dari `GET /api/dashboard-summary` dan maksimal 3 berkas terbaru dari `GET /api/cloud`.
    - Tidak memanggil `/api/kalender` atau `/api/kolaborasi` (sesuai batasan lingkup).
    - State loading, kosong (dengan Noti), error global, dan error per-panel (terpisah untuk summary & cloud) dengan tombol coba lagi.
    - Responsif: 1 kolom di mobile, 3 kolom sejajar tinggi di desktop (`>= 900px`).
  - **Navbar, Notifikasi, Footer & Shell** (`lib/shared/widgets/app_navbar.dart`, `app_footer.dart`, `main_shell.dart`, `lib/features/notifications/*`):
    - Header sticky: logo brand, menu bahasa (`ID`/`EN`), lonceng notifikasi dengan badge jumlah belum dibaca, menu profil (`Panel Admin` hanya muncul jika `user.isAdmin`, tombol Keluar memakai `ConfirmDialog`).
    - Polling `GET /api/notifications` setiap 60 detik saat login, mendukung `read`, `read-all`, `load more`, dan penggabungan notifikasi sistem dari `/api/dashboard-summary` dengan penyimpanan lokal `seen` per user (`sn:system-notif-seen:<userId>`).
    - Bottom navigation 4 tab (`Dashboard`, `Kalender`, `Cloud`, `Kolaborasi`) tampil pada lebar `< 768px` (sesuai `Navbar.module.css`). Pada layar desktop (`>= 768px`) selain dashboard, tautan navigasi tampil di tengah top bar.
    - Footer responsif 1 kolom (mobile) / 2 kolom (desktop `>= 768px`) dengan badge Android & iPhone "Segera hadir", kontak, dan 6 ikon sosial.
  - **Pengujian Widget** (`test/widget_test.dart`):
    - Seluruh pengujian lulus tanpa overflow pada `360x800`, `412x915`, dan `1280x800` (Landing page, Dashboard shell, AuthDrawer login/register, ComingSoonPage).

### Setengah Jadi
- Tidak ada file setengah jadi di Tahap 2.

### Belum Dikerjakan (Tahap 3 — menunggu konfirmasi user)
- Halaman **Profil** (`Profile.jsx`, `profil.png`) + preferensi notifikasi lokal (`shared_preferences`, key per user). Ubah nama & ganti password ditampilkan nonaktif/"Segera hadir".
- Halaman **Cloud** (`Cloud.jsx`, `cloud.png`) + upload/edit/hapus file, pin lokal (`shared_preferences`, key per user), tanpa tombol `DELETE /cloud/reset`.
- **Panel Admin 5 tab** (`admin-ringkasan.png`, `admin-pengguna.png`, `admin-konten.png`, `admin-pesan.png`, `admin-log.png`).

---

## Keputusan Penting & Perbedaan Visual yang Dicatat

1. **Ikon `Konfirmasi Password` di Register**: Di screenshot desktop `register.png` tidak tampak ikon kiri karena `Register.jsx` memakai `ri-lock-check-line` yang tidak ada di RemixIcon v4.7.0. Di Flutter diganti dengan `RemixIcons.shieldCheckLine` agar seragam dengan field lain.
2. **Highlight "Makin Seru" di Landing Page**: `Home.module.css` menambahkan garis bawah kuning miring dengan `::after`, namun di screenshot `landing-page-smart-noted.png` teks tampil biru polos `#1D4ED8`. Mengutamakan gambar acuan, teks ditampilkan biru tebal `#1D4ED8`.
3. **Isi Kartu Misi Hari Ini & Ruang Diskusi di Dashboard**: `GET /api/dashboard-summary` hanya mengembalikan jumlah (`total_tasks`, `active_rooms`) tanpa daftar judul/kode room. Sesuai aturan lingkup (tidak memanggil `/api/kalender` dan `/api/kolaborasi`), ketika jumlah `> 0` kartu menampilkan ringkasan jumlah dengan keterangan halaman detail segera hadir di mobile.
4. **Padding Bawah Footer di Mobile**: Di CSS web, `.app footer` menambah `92px` karena bottom nav berposisi `fixed`. Di Flutter, `Scaffold.bottomNavigationBar` sudah menyisakan ruang bar bawah secara otomatis, sehingga `AppFooter` memakai padding bawah normal `28px` agar tidak ada ruang kosong berlebih.
5. **Verifikasi Server & Screenshot Chrome**:
   - Pada saat verifikasi Tahap 2, server Laravel di `http://127.0.0.1:8000` tidak sedang berjalan (belum bisa uji login/data live).
   - Lingkungan CLI ini tidak dapat mengambil tangkapan layar Chrome secara langsung; verifikasi tata letak dilakukan lewat widget test multi-resolusi (`360x800`, `412x915`, `1280x800`) dan `flutter analyze`. Silakan jalankan aplikasi di Chrome (`flutter run -d chrome --dart-define=API_ORIGIN=http://127.0.0.1:8000`) lalu kirim screenshot jika ada detail visual yang perlu disempurnakan.

---

## Daftar Sisa Perbedaan untuk Dicek Saat Uji Visual User
- Bandingkan jarak vertikal & ukuran font landing page, auth drawer, dan dashboard di Chrome (desktop & mobile devtools 360px/412px) terhadap `landing-page-smart-noted.png`, `login.png`, `register.png`, dan `dashboard.png`.
- Pastikan tidak ada masalah CORS saat Chrome memanggil `http://127.0.0.1:8000/api` setelah Laravel dinyalakan.
- Uji data live `dashboard-summary` dan `cloud` (serta notifikasi polling) dengan akun nyata dari backend.
