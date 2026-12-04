import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_rbac_models.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/admins/admin_admin_management_screen.dart';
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

const _permissionNames = [
  'admin.content.view',
  'admin.content.create',
  'admin.content.edit',
  'admin.content.publish',
  'admin.content.delete',
  'admin.users.view',
  'admin.support.view',
  'admin.support.reply',
  'admin.admins.manage',
];

final _permissions = [
  for (final (i, name) in _permissionNames.indexed)
    AdminPermissionRecord(
      id: i + 1,
      name: name,
      description: '',
      group: 'admin',
    ),
];

const _contentPermissions = [
  'admin.content.view',
  'admin.content.create',
  'admin.content.edit',
  'admin.content.publish',
  'admin.content.delete',
];

const _admins = [
  AdminUser(
    id: 1,
    email: 'admin@kinderworld.app',
    name: 'Alaa',
    isActive: true,
    roles: ['super_admin'],
    permissions: _permissionNames,
    createdAt: '2026-01-10T08:00:00Z',
    updatedAt: '2026-11-01T12:00:00Z',
  ),
  AdminUser(
    id: 2,
    email: 'a.very.long.content.admin.address@kinderworld.app',
    name: 'Mona Salem With A Rather Long Name',
    isActive: true,
    roles: ['content_admin', 'support_admin'],
    permissions: [..._contentPermissions, 'admin.support.reply'],
  ),
  AdminUser(
    id: 3,
    email: 'karim@kinderworld.app',
    name: '',
    isActive: false,
    roles: [],
    permissions: [],
  ),
];

final _roles = [
  AdminRoleRecord(
    id: 1,
    name: 'super_admin',
    description: '',
    permissionCount: _permissionNames.length,
    adminCount: 1,
    permissions: _permissionNames,
  ),
  const AdminRoleRecord(
    id: 2,
    name: 'content_admin',
    description: '',
    permissionCount: 5,
    adminCount: 1,
    permissions: _contentPermissions,
  ),
  const AdminRoleRecord(
    id: 3,
    name: 'night_shift',
    description: 'Custom role made by hand',
    permissionCount: 0,
    adminCount: 0,
    permissions: [],
  ),
];

class _Repo extends AdminManagementRepository {
  _Repo({this.empty = false})
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final bool empty;
  final saved = <List<int>>[];

  @override
  Future<AdminPagedResponse<AdminUser>> fetchAdminUsers({
    String search = '',
    String status = 'all',
    int page = 1,
  }) async {
    final items = empty ? <AdminUser>[] : _admins;
    return AdminPagedResponse(
      items: items,
      pagination: {'page': 1, 'total_pages': 1, 'total': items.length},
    );
  }

  @override
  Future<AdminUser> fetchAdminUserDetail(int adminUserId) async =>
      _admins.firstWhere((admin) => admin.id == adminUserId);

  @override
  Future<List<AdminRoleRecord>> fetchRoles() async => _roles;

  @override
  Future<AdminRoleRecord> fetchRoleDetail(int roleId) async =>
      _roles.firstWhere((role) => role.id == roleId);

  @override
  Future<AdminPermissionsPayload> fetchPermissions() async =>
      AdminPermissionsPayload(
          items: _permissions, groups: {'admin': _permissions});

  @override
  Future<AdminRoleRecord> updateRolePermissions(
    int roleId,
    List<int> permissionIds,
  ) async {
    saved.add(permissionIds);
    return _roles.firstWhere((role) => role.id == roleId);
  }
}

Widget _host(_Repo repo, {String language = 'en', bool dark = false}) {
  return ProviderScope(
    overrides: [
      currentAdminProvider.overrideWithValue(_admins.first),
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
      home: const Scaffold(body: AdminAdminManagementScreen()),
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
  testWidgets('roles and permissions are named, not keys', (tester) async {
    _size(tester, 1280, 2000);
    await tester.pumpWidget(_host(_Repo()));
    await _settle(tester);

    expect(find.text('Refresh'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('super_admin'), findsNothing);
    expect(find.text('Content Admin'), findsOneWidget);
    // The super admin holds every permission: one pill, not a wall of keys.
    expect(find.text('All permissions'), findsOneWidget);
    expect(find.textContaining('admin.content'), findsNothing);
    expect(find.text('You'), findsWidgets);
    expect(find.text('No role yet'), findsOneWidget);
    expect(find.textContaining('2026-01-10T'), findsNothing);
  });

  testWidgets('a partial admin reads by area', (tester) async {
    _size(tester, 1280, 2000);
    await tester.pumpWidget(_host(_Repo()));
    await _settle(tester);

    await tester.tap(find.text('Mona Salem With A Rather Long Name').first);
    await _settle(tester);
    expect(find.text('Content'), findsOneWidget);
    expect(find.text('View, Add, Edit, Publish, Delete'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
  });

  testWidgets('Arabic names', (tester) async {
    _size(tester, 1280, 2000);
    await tester.pumpWidget(_host(_Repo(), language: 'ar'));
    await _settle(tester);
    expect(find.text('تحديث'), findsOneWidget);
    expect(find.text('كل الصلاحيات'), findsOneWidget);
  });

  testWidgets('role permissions save only after a change', (tester) async {
    _size(tester, 1280, 2000);
    final repo = _Repo();
    await tester.pumpWidget(_host(repo));
    await _settle(tester);

    await tester.tap(find.text('Roles & permissions'));
    await _settle(tester);
    await tester.tap(find.text('Content Admin').first);
    await _settle(tester);

    expect(find.text('Adds, edits and publishes content'), findsWidgets);
    expect(find.text('5 of 9 on'), findsOneWidget);
    // An unknown role keeps its own name and description.
    expect(find.text('night_shift'), findsOneWidget);
    expect(find.text('Custom role made by hand'), findsOneWidget);

    final save = find.ancestor(
      of: find.text('Save permissions'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.tap(find.widgetWithText(FilterChip, 'Reply'));
    await _settle(tester);
    expect(find.text('6 of 9 on'), findsOneWidget);
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);

    await tester.tap(save);
    await _settle(tester);
    expect(repo.saved.single.toSet(), {1, 2, 3, 4, 5, 8});
  });

  testWidgets('no admins: one empty state, no pager', (tester) async {
    _size(tester, 390, 1400);
    await tester.pumpWidget(_host(_Repo(empty: true)));
    await _settle(tester);
    expect(find.text('No admins match this search'), findsOneWidget);
    expect(find.text('Previous'), findsNothing);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('admins fit ($tag)', (tester) async {
          _size(tester, width, 2400);
          await tester.pumpWidget(
            _host(_Repo(), language: language, dark: dark),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);

          // The tab bar scrolls when the labels are wide.
          await tester.ensureVisible(find.byType(Tab).last);
          await _settle(tester);
          await tester.tap(find.byType(Tab).last);
          await _settle(tester);
          expect(tester.takeException(), isNull);
          expect(find.byType(FilterChip), findsWidgets);
        });
      }
    }
  }
}
