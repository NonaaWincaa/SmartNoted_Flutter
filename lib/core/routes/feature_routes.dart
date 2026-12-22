import 'package:go_router/go_router.dart';

import '../../features/calendar/presentation/calendar_page.dart';
import '../../features/collaboration/presentation/collaboration_page.dart';
import '../../shared/widgets/main_shell.dart';
import 'app_routes.dart';
import '../theme/app_colors.dart';

final List<GoRoute> featureRouteRegistry = [
  GoRoute(
    path: AppRoutes.calendar,
    builder: (context, state) => const MainShell(
      currentPath: AppRoutes.calendar,
      pageKey: PageThemeKey.calendar,
      child: CalendarPage(),
    ),
  ),
  GoRoute(
    path: AppRoutes.collaboration,
    builder: (context, state) => const MainShell(
      currentPath: AppRoutes.collaboration,
      pageKey: PageThemeKey.collab,
      child: CollaborationPage(),
    ),
  ),
];

final Set<String> featureRoutePaths = {
  for (final route in featureRouteRegistry) route.path,
};
