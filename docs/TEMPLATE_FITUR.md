# Panduan Template Fitur — Smart Noted Mobile (Flutter)

Panduan ini menjelaskan struktur folder dan pola baku untuk menambah atau mengganti fitur di aplikasi Flutter `smart_noted_mobile` agar konsisten dengan arsitektur project.

> Contoh di bawah saat ini memakai fitur **`auth`** (akan diperbarui ke **`cloud`** setelah refactor fitur Cloud selesai).

---

## 1. Struktur Folder Fitur

Setiap fitur berada di `lib/features/<nama_fitur>/` dengan tiga lapisan:

```text
lib/features/auth/
├── data/
│   └── auth_repository.dart        # Pemanggilan API (Dio), mapping respons -> model
├── domain/
│   └── user_model.dart             # Model data murni (fromJson/toJson)
└── presentation/
    ├── auth_controller.dart        # State & aksi via Riverpod (Notifier/AsyncNotifier)
    ├── auth_drawer.dart            # Halaman/layar utama (< 400 baris)
    └── widgets/
        ├── auth_form_alert.dart    # Widget pecahan khusus fitur ini
        ├── login_form.dart
        └── register_form.dart
```

Aturan ukuran file: usahakan setiap file `.dart` di bawah **400 baris**. Jika mulai panjang, pecah bagian UI ke `presentation/widgets/`.

---

## 2. Memanggil API lewat Repository & Controller Riverpod

**Jangan** memanggil `dioProvider` atau `Dio` langsung dari widget/halaman.

### Langkah A — Buat Repository (`data/<fitur>_repository.dart`)
Contoh dari `lib/features/auth/data/auth_repository.dart`:

```dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/user_model.dart';

class AuthRepository {
  const AuthRepository(this._dio);

  final Dio _dio;

  Future<UserModel?> fetchCurrentUser() async {
    final res = await _dio.get<Map<String, dynamic>>('/user');
    final rawUser = res.data?['user'];
    if (rawUser is Map<String, dynamic>) {
      return UserModel.fromJson(rawUser);
    }
    return null;
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
```

Catatan interceptor di `lib/core/network/api_client.dart`:
- Base URL diatur di `ApiConstants.baseUrl` (`http://10.0.2.2:8000/api` untuk emulator Android).
- Token `Bearer` dari `flutter_secure_storage` otomatis dikirim di setiap request.
- Error `401` (selain `/login` & `/register`) otomatis menghapus sesi dan mengarahkan user kembali ke landing (`/`).
- Error validasi `422` dipetakan per field lewat `ApiException.fromDioException(e)`.

### Langkah B — Gunakan di Controller / Halaman
Contoh di `lib/features/auth/presentation/auth_controller.dart`:

```dart
final fresh = await ref.read(authRepositoryProvider).fetchCurrentUser();
```

Untuk penanganan error di form/aksi, gunakan `ApiException.fromDioException(e, fallback: ...)` lalu tampilkan pesan error per field atau lewat `ref.read(toastProvider.notifier).error(...)`.

---

## 3. Menambah Terjemahan (ID & EN)

1. Buat file mixin di `lib/core/l10n/translations/<fitur>_translations.dart`. Contoh dari `auth_translations.dart`:

   ```dart
   import '../app_language.dart';

   mixin AuthTranslations {
     AppLanguage get lang;
     bool get isEn => lang == AppLanguage.en;

     String get loginTitle => isEn ? 'Welcome back!' : 'Selamat datang lagi!';
   }
   ```

2. Daftarkan mixin tersebut ke `with ...` pada class `AppStrings` di `lib/core/l10n/app_translations.dart`.
3. Pakai di widget:

   ```dart
   final t = AppStrings.of(ref.watch(languageProvider));
   Text(t.loginTitle, style: AppTextStyles.displayMd);
   ```

---

## 4. Menambah Rute di `app_routes.dart` & `app_router.dart`

1. Tambahkan konstanta path di `lib/core/routes/app_routes.dart`:

   ```dart
   static const String calendar = '/calendar';
   ```

2. Tambahkan `GoRoute` di `lib/core/routes/app_router.dart` (bungkus dengan `MainShell` agar navbar, bottom nav mobile, dan background halaman ikut tampil):

   ```dart
   GoRoute(
     path: AppRoutes.calendar,
     builder: (context, state) => const MainShell(
       currentPath: AppRoutes.calendar,
       pageKey: PageThemeKey.calendar,
       child: CalendarPage(),
     ),
   ),
   ```

3. Jika rute wajib login, pastikan path ada di `userOrAdminRoutes` (atau guard admin) pada `redirect` di `app_router.dart`.

---

## 5. Menambah Item Menu di Navbar & Bottom Navigation

- **Top navbar (layar lebar >= 768px)**: `lib/shared/widgets/app_navbar.dart` — daftar `navItems`:
  ```dart
  (AppRoutes.calendar, t.navCalendar),
  ```
- **Bottom navigation (HP < 768px)**: `lib/shared/widgets/navbar/app_bottom_nav.dart` — daftar `tabs`:
  ```dart
  (
    route: AppRoutes.calendar,
    label: t.navCalendar,
    icon: RemixIcons.calendarEventLine,
    activeIcon: RemixIcons.calendarEventFill,
  ),
  ```
- **Menu profil / admin**: `lib/shared/widgets/navbar/navbar_menus.dart`.

> Setiap halaman utama cukup memiliki **satu rute** dan **satu item menu**.

---

## 6. Mengganti Placeholder `/calendar` & `/collaboration`

Saat ini `/calendar` dan `/collaboration` sudah terdaftar satu rute dan satu item menu masing-masing, tetapi masih merender `ComingSoonPage`.

Untuk mengganti **Kalender**:
1. Buat folder `lib/features/calendar/` mengikuti struktur di bagian 1:
   - `data/calendar_repository.dart`
   - `domain/...`
   - `presentation/calendar_page.dart` (dan `presentation/widgets/`)
2. Tambahkan terjemahan di `lib/core/l10n/translations/calendar_translations.dart` dan gabungkan ke `AppStrings` di `lib/core/l10n/app_translations.dart`.
3. Buka `lib/core/routes/app_router.dart`, impor `CalendarPage`, lalu ganti blok `GoRoute(path: AppRoutes.calendar, ...)` dari `ComingSoonPage(...)` menjadi:

   ```dart
   GoRoute(
     path: AppRoutes.calendar,
     builder: (context, state) => const MainShell(
       currentPath: AppRoutes.calendar,
       pageKey: PageThemeKey.calendar,
       child: CalendarPage(),
     ),
   ),
   ```

4. Tidak perlu mengubah `app_routes.dart`, `app_navbar.dart`, maupun `app_bottom_nav.dart` karena rute dan item menunya sudah tersedia.

Untuk mengganti **Kolaborasi**, lakukan langkah yang persis sama untuk folder `lib/features/collaboration/` (`CollaborationPage`), `PageThemeKey.collab`, dan `GoRoute(path: AppRoutes.collaboration, ...)`.

---

## 7. Memakai Widget dari `lib/shared/widgets/`

Gunakan ulang widget yang sudah ada sebelum membuat baru:
- `AppButton` — tombol utama/sekunder/danger/ghost dengan efek 3D tekan.
- `AppCard` — kartu dengan border solid 2px dan bayangan keras opsional.
- `AppBadge` — pill/badge status.
- `AppTextField` — input teks, password, ikon prefix, helper, dan error per field.
- `ConfirmDialog` — dialog konfirmasi aksi destruktif / penting.
- `EmptyState` — kotak kosong putih solid dengan border solid 2px `AppColors.line`.
- `LoadingSpinner` — indikator loading seragam.
- `NotiMascot` — maskot vektor Noti (`senang`, `semangat`, `bingung`, `tidur`).
- `Toast` (`toastProvider`) — notifikasi melayang di pojok kanan bawah (`success`, `error`, `info`, `warning`).
- `MainShell` & `PageBackground` — kerangka halaman, navbar, bottom nav, dan latar dot-grid.

---

## 8. Aturan Desain Versi Mobile

Wajib dipatuhi di semua fitur:
1. **Tanpa dashed border**: jangan gunakan border/garis putus-putus (`DottedBorder`, `PathMetric`, `dashPattern`, dan sejenisnya). Semua border kartu, area unggah, dan empty state memakai border solid.
2. **Toast di pojok kanan bawah di atas bottom navigation**: selalu pakai `ref.read(toastProvider.notifier)` agar posisi, margin, tumpukan (maks 3), durasi (`3500ms`), dan jarak terhadap `AppSpacing.bottomNavHeight` otomatis benar.
3. **Empty state putih solid**: gunakan `EmptyState` (`AppColors.surface` dengan border solid 2px `AppColors.line`) **tanpa tombol tambahan** kecuali memang diperlukan untuk reset filter pencarian.
4. **Bayangan keras memakai `BoxShadow` dengan `blurRadius: 0`**: jangan gunakan properti `elevation` Material untuk gaya kartu/tombol 3D. Gunakan konstanta dari `AppShadows` di `lib/core/theme/app_spacing.dart`.
5. **Semua warna, jarak, radius, ikon, dan font dari `lib/core/theme/`**: pakai `AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppTextStyles`, `AppMotion`, dan `RemixIcons` (`app_icons.dart`). Jangan menulis literal `Color(0x...)` atau nama font langsung di halaman.
6. **Jangan mengubah `lib/core/` dan `lib/shared/` tanpa memberi tahu pemilik project**: kecuali menambah file mixin terjemahan baru yang didaftarkan di `app_translations.dart`.
