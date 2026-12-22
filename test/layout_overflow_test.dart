import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_noted_mobile/core/l10n/app_translations.dart';
import 'package:smart_noted_mobile/core/l10n/app_language.dart';
import 'package:smart_noted_mobile/core/theme/app_colors.dart';
import 'package:smart_noted_mobile/core/theme/app_icons.dart';
import 'package:smart_noted_mobile/core/theme/app_theme.dart';
import 'package:smart_noted_mobile/features/admin/presentation/admin_overview_tab.dart';
import 'package:smart_noted_mobile/features/admin/presentation/admin_shared.dart';
import 'package:smart_noted_mobile/features/admin/presentation/widgets/admin_overview_widgets.dart';
import 'package:smart_noted_mobile/features/admin/presentation/widgets/admin_user_card.dart';
import 'package:smart_noted_mobile/features/admin/presentation/widgets/admin_log_card.dart';
import 'package:smart_noted_mobile/features/cloud/domain/cloud_file_model.dart';
import 'package:smart_noted_mobile/features/cloud/presentation/widgets/cloud_file_card.dart'
    show CloudFileCard;
import 'package:smart_noted_mobile/features/cloud/presentation/widgets/cloud_list_widgets.dart'
    show CloudFileGrid;
import 'package:smart_noted_mobile/core/storage/prefs_storage.dart';
import 'package:smart_noted_mobile/features/dashboard/presentation/widgets/home_feature_card.dart';
import 'package:smart_noted_mobile/features/dashboard/presentation/widgets/home_hero.dart';
import 'package:smart_noted_mobile/features/dashboard/presentation/widgets/home_sections.dart';
import 'package:smart_noted_mobile/features/dashboard/presentation/widgets/home_steps_section.dart';
import 'package:smart_noted_mobile/features/profile/presentation/widgets/profile_identity_card.dart';
import 'package:smart_noted_mobile/features/profile/presentation/widgets/profile_settings_cards.dart';
import 'package:smart_noted_mobile/shared/widgets/noti_mascot.dart';

void main() {
  SharedPreferences.setMockInitialValues({});

  final widths = [
    320.0,
    360.0,
    393.0,
    412.0,
    600.0,
    768.0,
    900.0,
    1024.0,
    1280.0,
    1440.0,
  ];
  final scales = [1.0, 1.3, 1.5];

  for (final width in widths) {
    for (final scale in scales) {
      testWidgets(
        'Responsive layout gauntlet ${width.toInt()}dp textScale $scale',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(
            () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
          );

          final prefs = await SharedPreferences.getInstance();
          final t = AppStrings.of(AppLanguage.id);

          final longFile = CloudFileModel(
            id: 1,
            title:
                'namafilesangatpanjangtanpaspasinibenarbenarpanjangsekali.pdf',
            type: 'PDF',
            sizeBytes: 1073741824,
            sizeLabel: 'Ukuran dan tanggal sangat panjang',
            createdAt: DateTime(2026, 12, 22).toIso8601String(),
          );
          const shortFile = CloudFileModel(
            id: 2,
            title: 'A',
            type: 'PNG',
            sizeBytes: 120,
            sizeLabel: '120 B',
          );

          final feature = HomeFeatureData(
            tag: 'Bareng Teman',
            title: 'Ruang Kolaborasi',
            text: 'Catatan, tugas, dan pandangan',
            bg: AppColors.featureVioletBg,
            accent: AppColors.violet500,
            iconBg: AppColors.featureVioletIconBg,
            tagBg: AppColors.featureVioletTagBg,
            tagFg: AppColors.featureVioletTagFg,
            icon: RemixIcons.groupLine,
            expression: NotiExpression.semangat,
            floatDelaySec: 0,
            notiDelaySec: 0,
          );

          final kpiCards = [
            KpiCard(
              label: 'Penyimpanan Cloud',
              value: '0,1 GB',
              icon: RemixIcons.cloudLine,
              gradient: const [AppColors.mint500, AppColors.mintDark],
              chip: AdminPill.info('+0,0 GB'),
              metaText: '0 pengguna hampir penuh',
            ),
            KpiCard(
              label: 'Pengguna aktif',
              value: '6',
              icon: RemixIcons.userSmileLine,
              gradient: const [AppColors.blue600, AppColors.blue500],
              metaText: '6 dari 12 pengguna terdaftar',
            ),
          ];

          await tester.pumpWidget(
            ProviderScope(
              overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
              child: MaterialApp(
                theme: AppTheme.build(page: PageThemeKey.admin),
                home: Scaffold(
                  body: SingleChildScrollView(
                    padding: EdgeInsets.all(width < 600 ? 12 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (width < 520) ...[
                          HomeTopBar(
                            t: t,
                            isWide: false,
                            maxWidth: width,
                            onFeaturesTap: () {},
                            onStepsTap: () {},
                            onLoginTap: () {},
                            onRegisterTap: () {},
                          ),
                          const SizedBox(height: 12),
                          HomeHeroGraphic(t: t, isWide: false),
                          const SizedBox(height: 16),
                          HomeHeroContent(
                            t: t,
                            isWide: false,
                            onGetStarted: () {},
                            onSeeFeatures: () {},
                          ),
                        ],
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final label in [
                              'Ringkasan',
                              'Pengguna',
                              'Konten',
                              'Pesan Admin',
                              'Log aktivitas',
                            ])
                              SizedBox(
                                width: width < 600 ? (width - 32) / 2 : 170,
                                height: 48,
                                child: AdminFilterChip(
                                  label: label,
                                  active: label == 'Ringkasan',
                                  onTap: () {},
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (width < 520)
                          CloudFileGrid(
                            files: [longFile, shortFile],
                            pinned: false,
                            maxWidth: width - 24,
                            onOpen: (_) {},
                            onTogglePin: (_) {},
                            onDownload: (_) {},
                            onRename: (_) {},
                            onDelete: (_) {},
                          )
                        else
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: (width - 36) / 2,
                                child: CloudFileCard(
                                  file: longFile,
                                  pinned: false,
                                  onOpen: () {},
                                  onTogglePin: () {},
                                  onDownload: () {},
                                  onRename: () {},
                                  onDelete: () {},
                                ),
                              ),
                              SizedBox(
                                width: (width - 36) / 2,
                                child: CloudFileCard(
                                  file: shortFile,
                                  pinned: true,
                                  onOpen: () {},
                                  onTogglePin: () {},
                                  onDownload: () {},
                                  onRename: () {},
                                  onDelete: () {},
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 16),
                        AdminUserCard(
                          user: const {
                            'name': 'Administrator With A Very Long Name',
                            'email': 'administrator@example.com',
                            'role': 'user',
                            'cloud_used_percent': 92,
                          },
                          isSelf: false,
                          isLastAdmin: false,
                          isUpdating: false,
                          onRoleChange: (_) {},
                          onDelete: () {},
                          isEn: false,
                          youLabel: 'You',
                          lastActiveLabel: 'Terakhir aktif',
                          roleLabel: 'Peran',
                          deleteLabel: 'Hapus',
                          formattedLastActive: 'Beberapa menit yang lalu',
                          isRecentlyActive: true,
                          formattedStorage: '1.4 GB',
                        ),
                        const SizedBox(height: 16),
                        ProfileIdentityCard(
                          t: t,
                          isWide: width >= 820,
                          isDesktop: width >= 900,
                          displayName: 'Administrator',
                          email: 'administrator@example.com',
                          initials: 'AD',
                          roleLabel: t.profileRoleAdmin,
                          isAdmin: true,
                          isEmailVerified: true,
                        ),
                        const SizedBox(height: 16),
                        ProfileSecurityCard(t: t, onLogoutTap: () {}),
                        const SizedBox(height: 16),
                        if (width >= 900)
                          AdminLogCard(
                            log: const {
                              'action': 'send_announcement',
                              'target_name': 'Pengumuman',
                              'target_email': '',
                              'metadata': {
                                'title': 'Informasi akademik terbaru',
                                'recipients_count': 12,
                              },
                            },
                            isEn: false,
                            actionLabel: 'Kirim pengumuman',
                            formattedDate: '22 Des 2026, 03.24',
                            byLabel: 'Oleh Administrator',
                            recipientsLabel: 'Penerima',
                          ),
                        if (width >= 900) const SizedBox(height: 16),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: HomeFeatureCard(feature: feature),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: HomeFeatureCard(feature: feature),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        HomeStepsList(
                          t: t,
                          steps: const [
                            HomeStepData(
                              num: '1',
                              title: 'Daftar',
                              text: 'Deskripsi langkah pertama',
                            ),
                            HomeStepData(
                              num: '2',
                              title: 'Atur Jadwal',
                              text: 'Deskripsi langkah kedua',
                            ),
                            HomeStepData(
                              num: '3',
                              title: 'Nikmati',
                              text: 'Deskripsi langkah ketiga',
                            ),
                          ],
                          isWide: width >= 600,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (final card in kpiCards)
                              SizedBox(
                                width: (width - 36) / 2,
                                height: 236 + (scale - 1).clamp(0.0, 1.0) * 100,
                                child: card,
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AdminOverviewTab(
                          data: const {
                            'kpi': <String, dynamic>{},
                            'attention': [
                              {
                                'severity': 'important',
                                'badge_label': 'Perhatian',
                                'title': '6 pengguna belum memulai aktivitas',
                                'action_label': 'Lihat daftar',
                                'target_tab': 'users',
                              },
                            ],
                            'features': <dynamic>[],
                          },
                          loading: false,
                          error: '',
                          isEn: false,
                          onRetry: () {},
                          onNavigateUsers: ({filter = 'all'}) {},
                          onNavigateContent: (_) {},
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 50));

          expect(tester.takeException(), isNull);
          if (width >= 900) {
            final avatarRect = tester.getRect(find.text('AD'));
            final nameRect = tester.getRect(find.text('Administrator'));
            expect(nameRect.left, greaterThan(avatarRect.right));
            expect(nameRect.top, lessThan(avatarRect.bottom));
          }
        },
      );
    }
  }
}
