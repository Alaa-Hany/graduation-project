import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_child_record.dart';
import 'package:kinder_world/core/models/admin_management_activity.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/children/admin_child_details_screen.dart';
import 'package:kinder_world/features/admin/children/admin_children_screen.dart';
import 'package:kinder_world/features/admin/dashboard/admin_dashboard_screen.dart';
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

final _children = [
  AdminChildRecord.fromJson({
    'id': 27,
    'parent_id': 1,
    'name': 'عمر',
    'age': 7,
    'is_active': true,
    'date_of_birth': '2019-06-14',
    'created_at': '2026-03-05T10:00:00Z',
    'parent': {'id': 1, 'name': 'هناء أحمد', 'email': 'hana@example.com'},
  }),
  AdminChildRecord.fromJson({
    'id': 31,
    'parent_id': 3,
    'name': 'يوسف عبد الرحمن الطويل',
    'age': 9,
    'is_active': false,
    'parent': {
      'id': 3,
      'name': 'سارة محمود',
      'email': 'sara.mahmoud.family.account@example.com',
    },
  }),
  AdminChildRecord.fromJson({
    'id': 32,
    'parent_id': 2,
    'name': '',
    'is_active': true,
  }),
];

/// Answers in the shape the API really sends.
class _Repo extends AdminManagementRepository {
  _Repo({this.children = const []})
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final List<AdminChildRecord> children;

  @override
  Future<AdminPagedResponse<AdminChildRecord>> fetchChildren({
    String parentId = '',
    String age = '',
    bool? active,
    int page = 1,
  }) async =>
      AdminPagedResponse<AdminChildRecord>(
        items: children,
        pagination: {'page': 1, 'total_pages': 1, 'total': children.length},
      );

  @override
  Future<AdminChildRecord> fetchChildDetail(int childId) async =>
      _children.firstWhere((c) => c.id == childId);

  @override
  Future<AdminChildProgressDetails> fetchChildProgress(int childId) async =>
      AdminChildProgressDetails.fromJson({
        'summary': {'audit_count': 1, 'edit_count': 1, 'disable_count': 0},
        'recent_activity': [
          {
            'id': 9,
            'action': 'child.edit',
            'created_at': '2026-11-17T09:30:00Z',
          },
        ],
      });

  @override
  Future<AdminChildActivityLog> fetchChildActivityLog(int childId) async =>
      AdminChildActivityLog.fromJson({
        'items': [
          {
            'id': 9,
            'action': 'child.edit',
            'created_at': '2026-11-17T09:30:00Z',
          },
          {
            'id': 7,
            'action': 'child.deactivate',
            'created_at': '2026-10-02T12:00:00Z',
          },
        ],
      });

  @override
  Future<AdminChildAiBuddySummary> fetchChildAiBuddySummary(
    int childId,
  ) async =>
      AdminChildAiBuddySummary.fromJson({
        'child_id': childId,
        'visibility_mode': 'summary_and_metrics',
        'transcript_access': false,
        'parent_summary': 'يسأل عمر غالبًا عن الحيوانات والفضاء.',
        'usage_metrics': {
          'sessions_count': 12,
          'messages_count': 86,
          'allowed_count': 40,
          'refusal_count': 1,
          'safe_redirect_count': 2,
          'last_session_at': '2026-11-17T07:45:00Z',
        },
        'recent_flags': [
          {
            'message_id': 501,
            'occurred_at': '2026-11-15T17:20:00Z',
            'classification': 'needs_safe_redirect',
            'topic': 'personal_data',
          },
        ],
      });
}

const _admin = AdminUser(
  id: 1,
  email: 'admin@kinderworld.app',
  name: 'Alaa',
  isActive: true,
  roles: ['super_admin'],
  permissions: [
    'admin.children.view',
    'admin.children.edit',
    'admin.children.delete',
  ],
);

/// A signed-in admin for the dashboard frame.
class _SignedIn extends StateNotifier<AdminAuthState>
    implements AdminAuthNotifier {
  _SignedIn()
      : super(const AdminAuthState(
          status: AdminAuthStatus.authenticated,
          admin: _admin,
        ));

  @override
  Future<void> refreshProfile() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<Override> _overrides(List<AdminChildRecord> children) => [
      adminAuthProvider.overrideWith((ref) => _SignedIn()),
      currentAdminProvider.overrideWithValue(_admin),
      adminManagementRepositoryProvider
          .overrideWithValue(_Repo(children: children)),
    ];

ThemeData _theme(bool dark) => dark
    ? AppTheme.darkTheme(palette: ThemePalettes.defaultPalette)
    : AppTheme.lightTheme(palette: ThemePalettes.defaultPalette);

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

Widget _host(
  Widget child, {
  String language = 'en',
  bool dark = false,
  List<AdminChildRecord>? children,
}) {
  return ProviderScope(
    overrides: _overrides(children ?? _children),
    child: MaterialApp(
      theme: _theme(dark),
      locale: Locale(language),
      localizationsDelegates: _delegates,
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
  testWidgets('tapping a child opens their details page', (tester) async {
    _size(tester, 390, 1400);
    final router = GoRouter(
      initialLocation: Routes.adminChildren,
      routes: [
        GoRoute(
          path: Routes.adminChildren,
          builder: (_, __) => const Scaffold(body: AdminChildrenScreen()),
        ),
        GoRoute(
          path: '${Routes.adminChildren}/:id',
          builder: (_, state) => Text('details ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(_children),
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: _delegates,
          supportedLocales: const [Locale('en'), Locale('ar')],
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.text('عمر'));
    await tester.pumpAndSettle();
    expect(find.text('details 27'), findsOneWidget);
  });

  testWidgets('a short page starts at the top of the wide frame',
      (tester) async {
    _size(tester, 1280, 1200);
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(const []),
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: _delegates,
          supportedLocales: [Locale('en'), Locale('ar')],
          home: AdminDashboardScreen(activePath: Routes.adminChildren),
        ),
      ),
    );
    await _settle(tester);

    // App bar (~64) + page padding (24); centred it sat hundreds lower.
    expect(tester.getTopLeft(find.text('إدارة الأطفال')).dy, lessThan(120));
  });

  testWidgets('list: parent by name, row actions behind one menu',
      (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(const AdminChildrenScreen()));
    await _settle(tester);

    expect(find.text('هناء أحمد'), findsOneWidget);
    expect(find.text('Parent #2'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byTooltip('More'), findsNWidgets(_children.length));
  });

  testWidgets('an empty list says so', (tester) async {
    _size(tester, 390, 1200);
    await tester.pumpWidget(
      _host(const AdminChildrenScreen(), children: const []),
    );
    await _settle(tester);
    expect(find.byIcon(Icons.child_care_outlined), findsOneWidget);
  });

  testWidgets('details: no raw keys or ISO dates, audit trail shows',
      (tester) async {
    _size(tester, 1280, 1800);
    await tester.pumpWidget(
      _host(const AdminChildDetailsScreen(childId: 27), language: 'ar'),
    );
    await _settle(tester);

    expect(find.text('عمر'), findsOneWidget);
    expect(find.textContaining('2026-11-17T'), findsNothing);
    for (final raw in [
      'child.edit',
      'child.deactivate',
      'personal_data',
      'summary_and_metrics',
      'needs_safe_redirect',
    ]) {
      expect(find.textContaining(raw), findsNothing, reason: raw);
    }
    expect(find.text('تم تعديل الملف'), findsOneWidget);
    expect(find.text('تم تعطيل الملف'), findsOneWidget);
    expect(find.text('معلومات شخصية'), findsOneWidget);
    expect(find.text('86'), findsOneWidget);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('children list fits ($tag)', (tester) async {
          _size(tester, width, 2000);
          await tester.pumpWidget(
            _host(const AdminChildrenScreen(), language: language, dark: dark),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);
        });
        testWidgets('child details fit ($tag)', (tester) async {
          _size(tester, width, 2000);
          await tester.pumpWidget(
            _host(
              const AdminChildDetailsScreen(childId: 27),
              language: language,
              dark: dark,
            ),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
