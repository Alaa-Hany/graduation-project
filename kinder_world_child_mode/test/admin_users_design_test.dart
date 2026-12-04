import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_management_activity.dart';
import 'package:kinder_world/core/models/admin_parent_user.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_control_center_panel.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';
import 'package:kinder_world/features/admin/users/admin_user_details_screen.dart';
import 'package:kinder_world/features/admin/users/admin_users_screen.dart';
import 'package:logger/logger.dart';

class _Storage extends SecureStorage {
  @override
  Future<String?> getAuthToken() async => null;

  @override
  Future<String?> getUserRole() async => null;

  @override
  Future<String?> getChildSession() async => null;
}

const _users = [
  AdminParentUser(
    id: 1,
    email: 'hana@example.com',
    name: 'هناء أحمد',
    role: 'parent',
    isActive: true,
    plan: 'PREMIUM',
    childCount: 2,
    createdAt: '2026-03-02T10:00:00Z',
    updatedAt: '2026-11-17T09:30:00Z',
    children: [
      {'id': 27, 'name': 'عمر'},
      {'id': 28, 'name': 'ليلى'},
    ],
  ),
  AdminParentUser(
    id: 2,
    email: 'omar.khaled.family.account@example.com',
    name: 'عمر خالد',
    role: 'parent',
    isActive: false,
    plan: 'FAMILY_PLUS',
    childCount: 1,
    createdAt: null,
    updatedAt: null,
  ),
  AdminParentUser(
    id: 3,
    email: 'new.parent@example.com',
    name: '',
    role: 'parent',
    isActive: true,
    plan: 'FREE',
    childCount: 0,
    createdAt: null,
    updatedAt: null,
  ),
];

class _Repo extends AdminManagementRepository {
  _Repo({this.users = _users})
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final List<AdminParentUser> users;

  @override
  Future<AdminPagedResponse<AdminParentUser>> fetchUsers({
    String search = '',
    String status = 'all',
    int page = 1,
  }) async =>
      AdminPagedResponse<AdminParentUser>(
        items: users,
        pagination: {'page': 1, 'total_pages': 1, 'total': users.length},
      );

  @override
  Future<AdminParentUser> fetchUserDetail(int userId) async =>
      users.firstWhere((u) => u.id == userId);

  @override
  Future<AdminUserActivityDetails> fetchUserActivity(int userId) async =>
      AdminUserActivityDetails.fromJson({
        'user_id': userId,
        'summary': {
          'child_count': 2,
          'notification_count': 14,
          'support_ticket_count': 1,
          'last_updated_at': '2026-11-17T09:30:00Z',
        },
        'notifications': [
          {
            'id': 1,
            'title': 'وصل عمر إلى حد وقت الشاشة',
            'is_read': false,
            'created_at': '2026-11-17T08:10:00Z',
          },
        ],
        'support_tickets': <Map<String, dynamic>>[],
      });
}

const _admin = AdminUser(
  id: 1,
  email: 'admin@kinderworld.app',
  name: 'Alaa',
  isActive: true,
  roles: ['super_admin'],
  permissions: [
    'admin.users.view',
    'admin.users.edit',
    'admin.users.create',
    'admin.users.delete',
  ],
);

Widget _host(
  Widget child, {
  String language = 'en',
  bool dark = false,
  List<AdminParentUser> users = _users,
}) {
  return ProviderScope(
    overrides: [
      currentAdminProvider.overrideWithValue(_admin),
      adminManagementRepositoryProvider.overrideWithValue(_Repo(users: users)),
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
  testWidgets('users list: no dashboard panel, refresh says refresh',
      (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(const AdminUsersScreen(), language: 'ar'));
    await _settle(tester);

    expect(find.byType(AdminControlCenterPanel), findsNothing);
    expect(find.text('تحديث'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsNothing);
  });

  testWidgets('plans and statuses read in Arabic, not raw keys',
      (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(const AdminUsersScreen(), language: 'ar'));
    await _settle(tester);

    for (final raw in ['PREMIUM', 'FREE', 'FAMILY_PLUS']) {
      expect(find.text(raw), findsNothing, reason: raw);
    }
    expect(find.text('مميز'), findsOneWidget);
    expect(find.text('عائلي بلس'), findsOneWidget);
    expect(find.widgetWithText(AdminUserStatusPill, 'معطل'), findsOneWidget);
  });

  testWidgets('row actions sit behind one labelled menu', (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(const AdminUsersScreen()));
    await _settle(tester);

    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byTooltip('More'), findsNWidgets(_users.length));

    final menu = find.byIcon(Icons.more_vert_rounded).first;
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Disable'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('an empty search says so', (tester) async {
    _size(tester, 390, 1200);
    await tester.pumpWidget(
      _host(const AdminUsersScreen(), users: const []),
    );
    await _settle(tester);
    expect(find.text('No users match these filters'), findsOneWidget);
  });

  testWidgets('details: name leads, dates read in the app language',
      (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(
      _host(const AdminUserDetailsScreen(userId: 1), language: 'ar'),
    );
    await _settle(tester);

    expect(find.text('هناء أحمد'), findsOneWidget);
    expect(find.text('مميز'), findsOneWidget);
    expect(find.textContaining('2026-11-17T'), findsNothing);
    expect(find.text('عمر'), findsOneWidget);
    expect(find.text('لا توجد تذاكر'), findsOneWidget);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('users list fits ($tag)', (tester) async {
          _size(tester, width, 2000);
          await tester.pumpWidget(
            _host(const AdminUsersScreen(), language: language, dark: dark),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);
        });
        testWidgets('user details fit ($tag)', (tester) async {
          _size(tester, width, 2000);
          await tester.pumpWidget(
            _host(
              const AdminUserDetailsScreen(userId: 1),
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
