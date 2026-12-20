import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'app_footer.dart';
import 'app_navbar.dart';
import 'page_background.dart';

/// App shell mirroring `MainLayout` in `App.jsx`:
/// `PageBackground` -> sticky `AppTopNavbar` -> scrollable page body +
/// `AppFooter` -> fixed mobile `AppBottomNav` (shown when width `< 768px`,
/// matching `Navbar.module.css`).
class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.currentPath,
    required this.pageKey,
    required this.child,
    this.showFooter = true,
  });

  final String currentPath;
  final PageThemeKey pageKey;
  final Widget child;
  final bool showFooter;

  @override
  Widget build(BuildContext context) {
    final palette = PagePalette.forKey(pageKey);
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    return Theme(
      data: Theme.of(context).copyWith(
        extensions: [palette],
      ),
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
                      child,
                      if (showFooter) AppFooter(hasBottomNav: isMobile),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar:
            isMobile ? AppBottomNav(currentPath: currentPath) : null,
      ),
    );
  }
}
