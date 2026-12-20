import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_noted_mobile/core/storage/prefs_storage.dart';
import 'package:smart_noted_mobile/core/theme/app_colors.dart';
import 'package:smart_noted_mobile/core/theme/app_icons.dart';
import 'package:smart_noted_mobile/core/theme/app_theme.dart';
import 'package:smart_noted_mobile/features/auth/presentation/auth_drawer.dart';
import 'package:smart_noted_mobile/features/dashboard/presentation/dashboard_page.dart';
import 'package:smart_noted_mobile/features/placeholder/presentation/coming_soon_page.dart';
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
    testWidgets('Landing page renders without overflow at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await _mockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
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

    testWidgets('Dashboard shell renders without overflow at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await _mockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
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
  }

  testWidgets('AuthDrawer login & register render without overflow at 360px', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await _mockPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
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
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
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

  testWidgets('ComingSoonPage renders cleanly at 360px without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await _mockPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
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
