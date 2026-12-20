import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_noted_mobile/core/storage/prefs_storage.dart';
import 'package:smart_noted_mobile/core/theme/app_colors.dart';
import 'package:smart_noted_mobile/core/theme/app_icons.dart';
import 'package:smart_noted_mobile/core/theme/app_theme.dart';
import 'package:smart_noted_mobile/features/admin/presentation/admin_dashboard_page.dart';
import 'package:smart_noted_mobile/features/admin/presentation/admin_overview_tab.dart';
import 'package:smart_noted_mobile/features/auth/presentation/auth_drawer.dart';
import 'package:smart_noted_mobile/features/cloud/presentation/cloud_page.dart';
import 'package:smart_noted_mobile/features/dashboard/presentation/dashboard_page.dart';
import 'package:smart_noted_mobile/features/placeholder/presentation/coming_soon_page.dart';
import 'package:smart_noted_mobile/features/profile/presentation/profile_page.dart';
import 'package:smart_noted_mobile/main.dart';
import 'package:smart_noted_mobile/shared/widgets/main_shell.dart';

Future<SharedPreferences> _mockPrefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  for (final size in const [
    Size(360, 800),
    Size(412, 915),
    Size(1280, 800),
  ]) {
    testWidgets(
        'Landing page renders without overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await _mockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const SmartNotedApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(find.text('Smart Noted'), findsWidgets);
      expect(find.text('Ruang Belajar Mahasiswa #1'), findsOneWidget);
      expect(find.text('Semua yang Kamu Butuhin'), findsOneWidget);
      expect(find.text('Gak Pakai Ribet'), findsOneWidget);
    });

    testWidgets(
        'Dashboard shell renders without overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await _mockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.build(page: PageThemeKey.dashboard),
            home: const MainShell(
              currentPath: '/dashboard',
              pageKey: PageThemeKey.dashboard,
              child: DashboardPage(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));

      expect(tester.takeException(), isNull);
      expect(find.text('Misi Hari Ini'), findsOneWidget);
      expect(find.text('Cloud Materi'), findsOneWidget);
      expect(find.text('Ruang Diskusi'), findsOneWidget);
    });

    testWidgets(
        'Profile page renders without overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await _mockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.build(page: PageThemeKey.profile),
            home: const MainShell(
              currentPath: '/profile',
              pageKey: PageThemeKey.profile,
              child: ProfilePage(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));

      expect(tester.takeException(), isNull);
      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('Keamanan'), findsOneWidget);
      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Privasi'), findsOneWidget);
    });

    testWidgets(
        'Cloud page renders without overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await _mockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.build(page: PageThemeKey.cloud),
            home: const MainShell(
              currentPath: '/cloud',
              pageKey: PageThemeKey.cloud,
              child: CloudPage(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));

      expect(tester.takeException(), isNull);
      expect(find.text('Ruang Penyimpanan'), findsOneWidget);
      expect(find.text('Semua File'), findsOneWidget);
    });

    testWidgets(
        'Admin panel renders without overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await _mockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.build(page: PageThemeKey.admin),
            home: const MainShell(
              currentPath: '/admin',
              pageKey: PageThemeKey.admin,
              child: AdminDashboardPage(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));

      expect(tester.takeException(), isNull);
      expect(find.text('Panel Admin'), findsOneWidget);
      expect(find.text('Ringkasan'), findsOneWidget);
      expect(find.text('Pengguna'), findsOneWidget);
      expect(find.text('Konten'), findsOneWidget);
      expect(find.text('Pesan Admin'), findsOneWidget);
      expect(find.text('Log aktivitas'), findsOneWidget);
    });
  }

  testWidgets('Admin overview KPI & attention cards render at 360px',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(page: PageThemeKey.admin),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: AdminOverviewTab(
              loading: false,
              error: '',
              onRetry: () {},
              onNavigateUsers: ({filter = 'all'}) {},
              onNavigateContent: (_) {},
              data: const {
                'kpi': {
                  'active_users': {'count': 6, 'total_users': 11},
                  'new_users': {'count': 11, 'delta': 11},
                  'cloud_storage': {
                    'total_gb': 0.1,
                    'added_gb_7d': 0.1,
                    'near_full_count': 0,
                  },
                  'active_rooms': {
                    'count': 1,
                    'total_rooms': 1,
                    'created_7d': 1,
                  },
                },
                'attention': [
                  {
                    'key': 'not_started_users',
                    'severity': 'info',
                    'badge_label': 'Info',
                    'title': '6 pengguna belum memulai aktivitas',
                    'action_label': 'Lihat daftar',
                    'target_tab': 'users',
                    'target_filter': 'not_started',
                  },
                ],
                'features': [
                  {
                    'key': 'kalender',
                    'label': 'Kalender',
                    'unit': 'tugas dibuat',
                    'count_7d': 8,
                    'daily_series': [0, 1, 3, 2, 0, 2, 0],
                  },
                  {
                    'key': 'cloud',
                    'label': 'Cloud',
                    'unit': 'file diunggah',
                    'count_7d': 16,
                    'daily_series': [1, 2, 5, 4, 0, 3, 1],
                  },
                ],
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(find.text('Pengguna aktif'), findsOneWidget);
    expect(find.text('Penggunaan per fitur'), findsOneWidget);
  });

  testWidgets('AuthDrawer login & register render without overflow at 360px',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await _mockPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.build(page: PageThemeKey.dashboard),
          home: Scaffold(
            body: Stack(
              children: [
                const SizedBox.expand(),
                AuthDrawerOverlay(
                  mode: 'login',
                  onClose: () {},
                  onSwitchMode: (_, {email, successMessage}) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.takeException(), isNull);
    expect(find.text('Selamat Datang!'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.build(page: PageThemeKey.dashboard),
          home: Scaffold(
            body: Stack(
              children: [
                const SizedBox.expand(),
                AuthDrawerOverlay(
                  mode: 'register',
                  onClose: () {},
                  onSwitchMode: (_, {email, successMessage}) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.takeException(), isNull);
    expect(find.text('Ayo Bergabung!'), findsOneWidget);
  });

  testWidgets('ComingSoonPage renders cleanly at 360px without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await _mockPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.build(page: PageThemeKey.calendar),
          home: const ComingSoonPage(
            pageKey: PageThemeKey.calendar,
            title: 'Kalender Tugas',
            description: 'Segera hadir di versi mobile.',
            icon: RemixIcons.calendarEventLine,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(find.text('Kalender Tugas'), findsOneWidget);
    expect(find.text('Segera Hadir'), findsOneWidget);
  });
}
