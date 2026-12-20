# Fondasi Smart Noted Mobile (Tahap 1)

Dokumen ini merangkum keputusan arsitektur, struktur proyek, aset font/ikon, dan catatan pemetaan CSS → Flutter yang disiapkan pada **Tahap 1**.

## 1. Sumber Kebenaran & Aset Visual

- **Kode sumber desain (read-only):** `C:\laragon\www\SmartNoted-app\frontend`
  - `src/styles/tokens.css`, `src/styles/design-system.css`, `src/index.css`
  - `src/components/*.module.css` (`Button`, `Card`, `Navbar`, `Footer`, `PageBackground`, `ConfirmDialog`, `Noti`)
  - `src/components/{Noti,Toast,EmptyState,LoadingSpinner,ConfirmDialog,Brand,ProtectedRoute}.jsx`
  - `src/services/{api,errors}.js`, `src/App.jsx`, `src/hooks/useLang.js`, seluruh `*Translations.js` (kecuali kalender & kolaborasi)
- **Referensi visual (11 gambar desktop di `contohdesainflutter`):** seluruhnya sudah dibuka dan diverifikasi (`landing-page-smart-noted.png`, `login.png`, `register.png`, `dashboard.png`, `profil.png`, `cloud.png`, `admin-ringkasan.png`, `admin-pengguna.png`, `admin-konten.png`, `admin-pesan.png`, `admin-log.png`).

## 2. Pemeriksaan Font (Bundling)

| Font | Status di React | Keputusan Flutter |
| --- | --- | --- |
| **Baloo 2** (700, 800) | Aktif (`--font-display`) untuk judul, brand, nav, dan maskot Noti | **Di-bundle** di `assets/fonts/Baloo2-{Bold,ExtraBold}.ttf` |
| **Plus Jakarta Sans** (400–700) | Aktif (`--font-sans`) untuk body (15px, line-height 1.5), tombol, label | **Di-bundle** di `assets/fonts/PlusJakartaSans-{Regular,Medium,SemiBold,Bold}.ttf` |
| **Schibsted Grotesk** | Hanya muncul sebagai *fallback* CSS di belakang `var(--sn-font-display)` (yang selalu ter-resolve ke Baloo 2) | **Tidak di-bundle** |
| **Public Sans** | Hanya dimuat di `index.html`, tidak direferensikan di CSS yang dipakai | **Tidak di-bundle** |
| **RemixIcon v4.7.0** | Ikon UI dari `remixicon` | **Di-bundle** dari `frontend/node_modules/remixicon/fonts/remixicon.ttf` (`lib/core/theme/app_icons.dart`) |

> Catatan ikon: `ri-lock-check-line` tidak ada di RemixIcon v4.7.0; gunakan `RemixIcons.lock2Line` atau `RemixIcons.shieldCheckLine` sebagai pengganti.

## 3. Struktur Folder `lib/`

```text
lib/
  main.dart
  core/
    constants/api_constants.dart     # Base URL http://10.0.2.2:8000/api (override --dart-define=API_ORIGIN)
    l10n/
      app_language.dart              # Riverpod Notifier ('id' | 'en', default 'id') + SharedPreferences
      app_translations.dart          # String terjemahan dari *Translations.js, Navbar, Footer, Common
    network/
      api_client.dart                # Dio + interceptor Bearer + penanganan 401 & 422
      api_exception.dart             # Model error terpusat (statusCode, fieldErrors, network error)
    routes/
      app_routes.dart                # Konstanta path route
      app_router.dart                # go_router + guard login & role admin + placeholder
    storage/
      auth_storage.dart              # flutter_secure_storage (token) + SharedPreferences (cache user)
      prefs_storage.dart             # Wrapper SharedPreferences untuk bahasa, seen notif, pins, prefs
    theme/
      app_colors.dart                # Token warna tokens.css + PagePalette (6 tema halaman)
      app_icons.dart                 # Peta codepoint RemixIcons v4.7.0
      app_spacing.dart               # AppSpacing, AppRadius, AppBorders, AppShadows (blurRadius: 0), AppMotion
      app_text_styles.dart           # Baloo 2 & Plus Jakarta Sans (body 15px, lh 1.5)
      app_theme.dart                 # ThemeData + ThemeExtension<PagePalette>
  shared/widgets/
    app_badge.dart                   # Badge pill
    app_brand.dart                   # Port Brand.jsx (mark biru + 3 garis + Smart Noted)
    app_button.dart                  # Tombol 3D (primary, accent, secondary, danger; sm/md/lg; pill; loading/disabled)
    app_card.dart                    # Kartu 3D (border 2px #DDE5F5, radius 18, shadow 0 4px 0 #BDC9E1)
    app_text_field.dart              # Input berlabel + ikon kiri + toggle mata password + error inline
    confirm_dialog.dart              # Port ConfirmDialog.jsx (tone danger/primary, loading)
    empty_state.dart                 # Port EmptyState.jsx dengan border putus-putus
    loading_spinner.dart             # Port LoadingSpinner.jsx (inline & fullPage)
    noti_mascot.dart                 # Port vektor Noti.jsx (4 ekspresi + kedip, melayang, lambai, zZ, ?, tap bounce)
    page_background.dart             # Pola titik 24px, blob organik bergerak, watermark ikon per halaman
    toast.dart                       # Toast overlay (success/error/info)
  features/
    auth/
      domain/user_model.dart
      presentation/auth_controller.dart
    placeholder/
      presentation/coming_soon_page.dart    # Layar "Segera hadir" + Noti tidur (/calendar & /collaboration)
      presentation/stage1_preview_page.dart # Halaman uji komponen Tahap 1 (diganti di Tahap 2)
```

## 4. Paket yang Dipasang

- `flutter_riverpod: ^3.5.0` — state management (`Notifier` / `NotifierProvider`)
- `go_router: ^18.2.1` — navigasi & guard login/role admin
- `dio: ^5.11.1` — HTTP client, interceptor Bearer, error mapping 401/422
- `flutter_secure_storage: ^11.2.0` — penyimpanan aman token Sanctum
- `shared_preferences: ^2.5.6` — preferensi lokal (bahasa, seen system notif, pin Cloud & toggle notifikasi pada Tahap 3)

## 5. Hal yang Tidak Bisa Dipetakan 1:1 dari CSS ke Flutter & Solusinya

1. **Bayangan keras di dalam tombol 3D (`transform: translateY(-4px)` + `box-shadow: 0 4px 0`)**
   - *Kendala CSS→Flutter:* Flutter tidak punya `outline` / `filter: brightness(0.97)` dan widget yang terangkat keluar batas atas dapat terpotong (`clip`).
   - *Solusi:* `AppButton` memberi `Padding(top: 4)` sebagai ruang aman di atas container outer border `2px #0F1E5C`, lalu `AnimatedContainer` bagian dalam digeser `Matrix4.translationValues(0, -4, 0)` dengan `BoxShadow(offset: Offset(0, 4), blurRadius: 0)`. Saat ditekan (`onTapDown`), offset turun ke `0` dan shadow menyusut ke `0`.
2. **Organic blob `border-radius: 58% 42% 46% 54% / 52% 48% 52% 48%`**
   - *Kendala CSS→Flutter:* `BorderRadius` Flutter hanya menerima sudut sirkular/eliptikal simetris, bukan persentase 8-nilai CSS.
   - *Solusi:* Digambar dengan `CustomPainter` (`_OrganicBlobPainter`) memakai kurva `cubicTo` dan animasi `AnimationController` drift lambat 18 detik, mengikuti ukuran mobile CSS (`220x210` & `240x220`).
3. **SVG Noti & animasi CSS `@keyframes` (`transform-box: fill-box`)**
   - *Kendala CSS→Flutter:* `flutter_svg` tidak mendukung animasi CSS keyframes di dalam SVG.
   - *Solusi:* `NotiMascot` mem-port seluruh koordinat path SVG dari `Noti.jsx` langsung ke `CustomPainter` (`_NotiPainter`) dengan dua `AnimationController` (`_loop` untuk melayang/kedip/pupil/lambai/`zZ`/`?` dan `_bounce` untuk pantulan saat diketuk), serta menghormati `MediaQuery.disableAnimationsOf(context)`.
4. **Border dashed CSS (`border: 1.5px dashed`)**
   - *Kendala CSS→Flutter:* `BoxDecoration.border` tidak mendukung garis putus-putus bawaan.
   - *Solusi:* `EmptyState` memakai `_DashedBorderPainter` menggunakan `PathMetrics.extractPath`.
5. **Efek `backdrop-filter: blur(2px)` pada dialog konfirmasi**
   - *Solusi:* Menggunakan `barrierColor: Color(0x6B0B1B4D)` (`rgba(11, 27, 77, 0.42)`). Panel Auth samping di Tahap 2 dapat menambahkan `BackdropFilter` untuk efek buram sesuai gambar acuan.
6. **Pseudo-element & media query desktop→mobile**
   - *Solusi:* Menggunakan konstanta mobile `<= 767px` dari `index.css` & `Navbar.module.css` (`topBarHeightMobile: 64`, `bottomNavClearance: 80`, `footerBottomClearance: 92`, watermark `88`/`76`). Bottom navigation lengkap dibangun di Tahap 2.
7. **State `:hover` & `focus-visible` Web**
   - *Solusi:* Pada perangkat sentuh digantikan efek tekan (`onTapDown`/`onTapUp`) dengan `splashFactory: NoSplash.splashFactory` agar gaya retro-3D tetap konsisten tanpa ripple Material.
8. **Fallback `ri-lock-check-line` & `window` event bus**
   - *Solusi:* Event `sn-lang-change`, `sn-auth-unauthorized`, dan `sn-auth-logout` diganti dengan `Notifier` Riverpod (`languageProvider`, `authControllerProvider`, dan `unauthorizedCallbackProvider`).

## 6. Catatan Teknis Lain

- `ApiConstants.resolveFileUrl` otomatis mengubah host `127.0.0.1` / `localhost` dari Laravel menjadi `http://10.0.2.2:8000` (atau nilai `--dart-define=API_ORIGIN`).
- Route `/calendar` dan `/collaboration` sudah mengarah ke `ComingSoonPage` dengan maskot Noti ekspresi `tidur`, dan dijaga oleh guard login sesuai `App.jsx`.
- Folder `smart_noted_mobile` memiliki repositori git terpisah dari `SmartNoted-app` (tidak ada perubahan maupun commit di repo Laravel/React).
