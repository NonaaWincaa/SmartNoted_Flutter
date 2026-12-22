import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_translations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../shared/widgets/coming_soon_page.dart';

class CollaborationPage extends ConsumerWidget {
  const CollaborationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(ref.watch(languageProvider));
    return ComingSoonPage(
      pageKey: PageThemeKey.collab,
      title: strings.collabPlaceholderTitle,
      description: strings.collabPlaceholderDesc,
      icon: RemixIcons.teamLine,
      embedded: true,
    );
  }
}
