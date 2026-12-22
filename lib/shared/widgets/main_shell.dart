import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'app_footer.dart';
import 'app_navbar.dart';
import 'page_background.dart';

/// App shell mirroring `MainLayout` in `App.jsx`:
/// `PageBackground` -> sticky `AppTopNavbar` -> scrollable page body -> fixed
/// `AppBottomNav` (shown when width `< 900px`). Footer is opt-in and disabled
/// by default.
class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.currentPath,
    required this.pageKey,
    required this.child,
    this.showFooter = false,
  });

  final String currentPath;
  final PageThemeKey pageKey;
  final Widget child;
  final bool showFooter;

  @override
  Widget build(BuildContext context) {
    final palette = PagePalette.forKey(pageKey);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 900;
    final pageContent = screenWidth >= 900
        ? Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: child,
            ),
          )
        : child;

    return Theme(
      data: Theme.of(context).copyWith(extensions: [palette]),
      child: Scaffold(
        backgroundColor: palette.background,
        body: PageBackground(
          page: pageKey,
          child: Column(
            children: [
              AppTopNavbar(currentPath: currentPath),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      pageContent,
                      if (showFooter) AppFooter(hasBottomNav: isMobile),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: isMobile
            ? AppBottomNav(currentPath: currentPath)
            : null,
      ),
    );
  }
}
