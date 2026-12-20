import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/placeholder/presentation/coming_soon_page.dart';
import '../../features/placeholder/presentation/stage1_preview_page.dart';
import '../l10n/app_language.dart';
import '../l10n/app_translations.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import 'app_routes.dart';

/// Bridges Riverpod auth updates to `GoRouter.refreshListenable`.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(this._ref) {
    _sub = _ref.listen<AuthState>(
      authControllerProvider,
      (_, _) => notifyListeners(),
    );
  }

  final Ref _ref;
  late final ProviderSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

/// Application router mirroring `frontend/src/App.jsx` routes, auth guard,
/// and admin role guard.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final path = state.matchedLocation;

      // Mirror React redirects: /login -> /?auth=login, /register -> /?auth=register
      if (path == AppRoutes.login) {
        return '${AppRoutes.home}?auth=login';
      }
      if (path == AppRoutes.register) {
        return '${AppRoutes.home}?auth=register';
      }

      final auth = ref.read(authControllerProvider);

      // While restoring token from flutter_secure_storage, don't bounce away prematurely.
      if (auth.status == AuthStatus.initializing) {
        return null;
      }

      const userOrAdminRoutes = {
        AppRoutes.dashboard,
        AppRoutes.profile,
        AppRoutes.calendar,
        AppRoutes.cloud,
        AppRoutes.collaboration,
      };

      final requiresAuth =
          userOrAdminRoutes.contains(path) || path == AppRoutes.admin;

      if (requiresAuth && !auth.isAuthenticated) {
        return '${AppRoutes.home}?auth=login';
      }

      if (path == AppRoutes.admin && !auth.isAdmin) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) {
          final authMode = state.uri.queryParameters['auth'];
          return Stage1PreviewPage(
            stageLabel: 'Fondasi Tahap 1',
            pageKey: PageThemeKey.dashboard,
            authModeHint: authMode,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const Stage1PreviewPage(
          stageLabel: 'Dashboard (Tahap 2)',
          pageKey: PageThemeKey.dashboard,
        ),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const Stage1PreviewPage(
          stageLabel: 'Profil (Tahap 3)',
          pageKey: PageThemeKey.profile,
        ),
      ),
      GoRoute(
        path: AppRoutes.cloud,
        builder: (context, state) => const Stage1PreviewPage(
          stageLabel: 'Cloud (Tahap 3)',
          pageKey: PageThemeKey.cloud,
        ),
      ),
      GoRoute(
        path: AppRoutes.calendar,
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            final t = AppStrings.of(ref.watch(languageProvider));
            return ComingSoonPage(
              pageKey: PageThemeKey.calendar,
              title: t.calendarPlaceholderTitle,
              description: t.calendarPlaceholderDesc,
              icon: RemixIcons.calendarEventLine,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.collaboration,
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            final t = AppStrings.of(ref.watch(languageProvider));
            return ComingSoonPage(
              pageKey: PageThemeKey.collab,
              title: t.collabPlaceholderTitle,
              description: t.collabPlaceholderDesc,
              icon: RemixIcons.teamLine,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (context, state) => const Stage1PreviewPage(
          stageLabel: 'Panel Admin (Tahap 3)',
          pageKey: PageThemeKey.admin,
        ),
      ),
    ],
    errorBuilder: (context, state) => Consumer(
      builder: (context, ref, _) {
        final t = AppStrings.of(ref.watch(languageProvider));
        return ComingSoonPage(
          pageKey: PageThemeKey.dashboard,
          title: '404',
          description: t.genericError,
          icon: RemixIcons.errorWarningLine,
        );
      },
    ),
  );
});
