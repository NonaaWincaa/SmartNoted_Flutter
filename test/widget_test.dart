import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_noted_mobile/core/storage/prefs_storage.dart';
import 'package:smart_noted_mobile/core/theme/app_colors.dart';
import 'package:smart_noted_mobile/core/theme/app_icons.dart';
import 'package:smart_noted_mobile/core/theme/app_theme.dart';
import 'package:smart_noted_mobile/features/placeholder/presentation/coming_soon_page.dart';
import 'package:smart_noted_mobile/main.dart';

void main() {
  testWidgets('SmartNotedApp renders Stage 1 foundation preview at 360px', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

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
    final texts = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).toList();
    expect(find.text('Smart Noted'), findsOneWidget, reason: 'Found texts: $texts');
    expect(find.text('Fondasi Tahap 1'), findsOneWidget);
  });

  testWidgets('ComingSoonPage renders cleanly at 360px without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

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
