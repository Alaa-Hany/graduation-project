import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_audit_log.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/audit/admin_audit_logs_screen.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:logger/logger.dart';

class _Storage extends SecureStorage {
  @override
  Future<String?> getAuthToken() async => null;

  @override
  Future<String?> getUserRole() async => null;

  @override
  Future<String?> getChildSession() async => null;
}

final _logs = <Map<String, dynamic>>[
  {
    'id': 1,
    'action': 'user.disable',
    'entity_type': 'user',
    'entity_id': '42',
    'admin': {'email': 'a.very.long.admin.address.for.testing@kinderworld.app'},
    'ip_address': '41.33.120.7',
    'user_agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131',
    'created_at': '2026-11-17T09:30:00Z',
  },
  {
    'id': 2,
    'action': 'admin_auth.login_failed',
    'entity_type': 'admin_auth',
    'entity_id': '',
    'timestamp': '2026-11-16T15:10:00Z',
  },
  {
    'id': 3,
    'action': 'brand.new_action',
    'entity_type': 'gizmo',
    'entity_id': '7',
    'admin': {'email': 'admin@kinderworld.app'},
  },
];

class _Repo extends AdminManagementRepository {
  _Repo({this.empty = false})
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final bool empty;
  final actions = <String>[];

  @override
  Future<AdminPagedResponse<AdminAuditLog>> fetchAuditLogs({
    String adminId = '',
    String action = '',
    String dateFrom = '',
    String dateTo = '',
    int page = 1,
  }) async {
    actions.add(action);
    final items = empty
        ? <AdminAuditLog>[]
        : [for (final json in _logs) AdminAuditLog.fromJson(json)];
    return AdminPagedResponse(
      items: items,
      pagination: {'page': 1, 'total_pages': 1, 'total': items.length},
    );
  }
}

const _admin = AdminUser(
  id: 1,
  email: 'admin@kinderworld.app',
  name: 'Alaa',
  isActive: true,
  roles: ['super_admin'],
  permissions: ['admin.audit.view'],
);

Widget _host(_Repo repo, {String language = 'en', bool dark = false}) {
  return ProviderScope(
    overrides: [
      currentAdminProvider.overrideWithValue(_admin),
      adminManagementRepositoryProvider.overrideWithValue(repo),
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
      home: const Scaffold(body: AdminAuditLogsScreen()),
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void _size(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('actions and entities are named, not keys', (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(_Repo()));
    await _settle(tester);

    expect(find.text('Refresh'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Disabled a user'), findsOneWidget);
    expect(find.text('User #42'), findsOneWidget);
    expect(find.text('user.disable'), findsNothing);
    expect(find.text('Failed sign-in'), findsOneWidget);
    // No admin on a failed sign-in: the system did it.
    expect(find.text('By System'), findsOneWidget);
    // Unknown keys still show something.
    expect(find.text('brand.new_action'), findsOneWidget);
    expect(find.textContaining('2026-11-17T'), findsNothing);
  });

  testWidgets('Arabic names', (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(_Repo(), language: 'ar'));
    await _settle(tester);
    expect(find.text('تعطيل مستخدم'), findsOneWidget);
    expect(find.text('مستخدم رقم 42'), findsOneWidget);
    expect(find.text('تحديث'), findsOneWidget);
  });

  testWidgets('picking an action filters by its key', (tester) async {
    _size(tester, 1280, 1600);
    final repo = _Repo();
    await tester.pumpWidget(_host(repo));
    await _settle(tester);

    await tester.tap(find.text('All actions'));
    await _settle(tester);
    await tester.tap(find.text('Published content').last);
    await _settle(tester);
    expect(repo.actions.last, 'content.publish');
    expect(find.text('Clear'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await _settle(tester);
    expect(repo.actions.last, '');
    expect(find.text('Clear'), findsNothing);
  });

  testWidgets('no logs: one empty state, no pager', (tester) async {
    _size(tester, 390, 1400);
    await tester.pumpWidget(_host(_Repo(empty: true)));
    await _settle(tester);
    expect(find.byIcon(Icons.manage_search_rounded), findsOneWidget);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('audit fits ($tag)', (tester) async {
          _size(tester, width, 2000);
          await tester.pumpWidget(
            _host(_Repo(), language: language, dark: dark),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
