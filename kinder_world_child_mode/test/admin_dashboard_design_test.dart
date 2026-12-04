import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_analytics_overview.dart';
import 'package:kinder_world/core/models/admin_audit_log.dart';
import 'package:kinder_world/core/models/admin_cms_models.dart';
import 'package:kinder_world/core/models/admin_support_ticket.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/dashboard/admin_home_tab.dart';
import 'package:kinder_world/features/admin/dashboard/admin_sidebar.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/router.dart';
import 'package:logger/logger.dart';

class _Storage extends SecureStorage {
  @override
  Future<String?> getAuthToken() async => null;

  @override
  Future<String?> getUserRole() async => null;

  @override
  Future<String?> getChildSession() async => null;
}

class _Repo extends AdminManagementRepository {
  _Repo()
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  @override
  Future<AdminAnalyticsOverview> fetchAnalyticsOverview() async =>
      const AdminAnalyticsOverview(
        kpis: {
          'total_users': 128,
          'active_children': 64,
          'open_tickets': 3,
          'activities_today': 212,
        },
        subscriptionsByPlan: {},
        paidSubscriptions: 0,
        freeSubscriptions: 0,
        usageSummary: {},
        recentTickets: [],
      );

  @override
  Future<AdminPagedResponse<AdminAuditLog>> fetchAuditLogs({
    String adminId = '',
    String action = '',
    String dateFrom = '',
    String dateTo = '',
    int page = 1,
  }) async =>
      const AdminPagedResponse<AdminAuditLog>(items: [], pagination: {});

  @override
  Future<AdminPagedResponse<AdminSupportTicket>> fetchSupportTickets({
    String status = '',
    String category = '',
    int page = 1,
  }) async =>
      const AdminPagedResponse<AdminSupportTicket>(items: [], pagination: {});

  @override
  Future<AdminCmsCatalogResponse> fetchCmsCatalog({String axisKey = ''}) async =>
      const AdminCmsCatalogResponse(categories: [], axes: [
        AdminCmsAxisSummary(
          key: 'educational',
          titleEn: 'Educational',
          titleAr: 'تعليمي',
          categoryCount: 6,
          contentCount: 84,
          quizCount: 12,
        ),
      ]);
}

const _admin = AdminUser(
  id: 1,
  email: 'admin@kinderworld.app',
  name: 'Alaa',
  isActive: true,
  roles: ['super_admin'],
  permissions: [
    'admin.users.view',
    'admin.children.view',
    'admin.content.view',
    'admin.analytics.view',
    'admin.support.view',
    'admin.audit.view',
    'admin.settings.edit',
  ],
);

Widget _host(Widget child, {String language = 'en', bool dark = false}) {
  return ProviderScope(
    overrides: [
      currentAdminProvider.overrideWithValue(_admin),
      adminManagementRepositoryProvider.overrideWithValue(_Repo()),
    ],
    child: MaterialApp(
      theme: dark
          ? AppTheme.darkTheme(palette: ThemePalettes.defaultPalette)
          : AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
      locale: Locale(language),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Scaffold(body: child),
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void _size(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the four stat cards share one row on a wide screen',
      (tester) async {
    _size(tester, 1280, 2400);
    await tester.pumpWidget(_host(const AdminHomeTab()));
    await _settle(tester);

    final top = tester.getTopLeft(find.text('128')).dy;
    for (final value in ['64', '212', '3']) {
      expect(tester.getTopLeft(find.text(value)).dy, top, reason: value);
    }
  });

  testWidgets('stat cards go two to a row on a phone', (tester) async {
    _size(tester, 390, 3000);
    await tester.pumpWidget(_host(const AdminHomeTab()));
    await _settle(tester);

    final first = tester.getTopLeft(find.text('128')).dy;
    expect(tester.getTopLeft(find.text('64')).dy, first);
    expect(tester.getTopLeft(find.text('212')).dy, greaterThan(first));
  });

  testWidgets('roles and axis names read in Arabic', (tester) async {
    _size(tester, 1280, 2400);
    await tester.pumpWidget(_host(const AdminHomeTab(), language: 'ar'));
    await _settle(tester);

    expect(find.text('super_admin'), findsNothing);
    expect(find.text('المسؤول العام'), findsOneWidget);
    expect(find.text('تعليمي'), findsOneWidget);
  });

  testWidgets('section links do not repeat the stat numbers', (tester) async {
    _size(tester, 1280, 2400);
    await tester.pumpWidget(_host(const AdminHomeTab()));
    await _settle(tester);

    expect(find.text('128'), findsOneWidget);
    expect(find.text('64'), findsOneWidget);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        testWidgets(
            'home fits ($language, dark: $dark, ${width.toInt()} wide)',
            (tester) async {
          _size(tester, width, 3000);
          await tester.pumpWidget(
            _host(const AdminHomeTab(), language: language, dark: dark),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('sidebar keeps logout inside the list and has no shortcuts',
      (tester) async {
    // Tall enough that the list builds its last row.
    _size(tester, 1280, 1200);
    await tester.pumpWidget(
      _host(
        const Row(
          children: [
            AdminSidebar(embedded: true, selectedRoute: Routes.adminDashboard),
            Expanded(child: SizedBox()),
          ],
        ),
        language: 'ar',
      ),
    );
    await _settle(tester);

    final sidebar = find.byType(AdminSidebar);
    expect(
      find.descendant(of: sidebar, matching: find.byType(FilledButton)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.descendant(of: sidebar, matching: find.byType(ListView)),
        matching: find.text('تسجيل الخروج'),
      ),
      findsOneWidget,
    );
    expect(find.text('المسؤول العام'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
