import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/routes/app_router.dart';
import 'core/storage/prefs_storage.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/toast.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const SmartNotedApp(),
    ),
  );
}

class SmartNotedApp extends ConsumerWidget {
  const SmartNotedApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Smart Noted',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(page: PageThemeKey.dashboard),
      routerConfig: router,
      builder: (context, child) {
        return AppToastOverlay(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
