import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_subscription_models.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/settings/admin_system_settings_screen.dart';
import 'package:kinder_world/features/admin/shared/admin_control_center_panel.dart';
import 'package:logger/logger.dart';

class _Storage extends SecureStorage {
  @override
  Future<String?> getAuthToken() async => null;

  @override
  Future<String?> getUserRole() async => null;

  @override
  Future<String?> getChildSession() async => null;
}

Map<String, dynamic> _json({bool maintenance = false}) => {
      'settings': {
        'maintenance_mode': {
          'id': 1,
          'key': 'maintenance_mode',
          'value_json': maintenance,
          'updated_by': 1,
          'updated_at': '2026-11-18T10:15:00Z',
        },
      },
      'effective': {
        'maintenance_mode': maintenance,
        'registration_enabled': true,
        'ai_buddy_enabled': true,
        'feature_flags': {
          'support_center': true,
          'analytics_dashboard': true,
          'cms': false,
          'brand_new_flag': true,
        },
        'defaults': {'default_plan': 'FREE', 'default_child_limit': 1},
      },
    };

class _Repo extends AdminManagementRepository {
  _Repo({this.maintenance = false})
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final bool maintenance;
  final updates = <Map<String, dynamic>>[];

  @override
  Future<AdminSystemSettingsPayload> fetchAdminSettings() async =>
      AdminSystemSettingsPayload.fromJson(_json(maintenance: maintenance));

  @override
  Future<AdminSystemSettingsPayload> updateAdminSettings(
    Map<String, dynamic> payload,
  ) async {
    updates.add(payload);
    final json = _json(maintenance: maintenance);
    (json['effective'] as Map<String, dynamic>).addAll(payload);
    return AdminSystemSettingsPayload.fromJson(json);
  }
}

const _admin = AdminUser(
  id: 1,
  email: 'admin@kinderworld.app',
  name: 'Alaa',
  isActive: true,
  roles: ['super_admin'],
  permissions: ['admin.settings.edit'],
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
      home: const Scaffold(body: AdminSystemSettingsScreen()),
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

Finder _saveButton() => find.ancestor(
      of: find.text('Save'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );

void main() {
  testWidgets('no control panel, named flags, one refresh', (tester) async {
    _size(tester, 1280, 1400);
    await tester.pumpWidget(_host(_Repo()));
    await _settle(tester);

    expect(find.byType(AdminControlCenterPanel), findsNothing);
    expect(find.text('Refresh'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('App access'), findsOneWidget);
    expect(find.text('Support center'), findsOneWidget);
    expect(find.text('support_center'), findsNothing);
    // A flag the app doesn't know yet still shows.
    expect(find.text('brand_new_flag'), findsOneWidget);
    expect(find.text('Free'), findsOneWidget);
    expect(find.textContaining('Last changed'), findsOneWidget);
    expect(find.textContaining('2026-11-18T'), findsNothing);
    // Maintenance is off: no warning.
    expect(find.textContaining('Maintenance mode is on'), findsNothing);
  });

  testWidgets('maintenance on shows a warning', (tester) async {
    _size(tester, 390, 1600);
    await tester.pumpWidget(_host(_Repo(maintenance: true)));
    await _settle(tester);
    expect(find.textContaining('Maintenance mode is on'), findsOneWidget);
  });

  testWidgets('defaults save only after a change', (tester) async {
    _size(tester, 1280, 1400);
    final repo = _Repo();
    await tester.pumpWidget(_host(repo));
    await _settle(tester);

    expect(tester.widget<FilledButton>(_saveButton()).onPressed, isNull);

    await tester.tap(find.text('Free'));
    await _settle(tester);
    await tester.tap(find.text('Premium').last);
    await _settle(tester);
    await tester.enterText(find.byType(TextField).last, '3');
    await _settle(tester);

    await tester.tap(_saveButton());
    await _settle(tester);
    expect(repo.updates.single, {
      'defaults': {'default_plan': 'PREMIUM', 'default_child_limit': 3},
    });
  });

  testWidgets('Arabic names', (tester) async {
    _size(tester, 1280, 1400);
    await tester.pumpWidget(_host(_Repo(), language: 'ar'));
    await _settle(tester);
    expect(find.text('تحديث'), findsOneWidget);
    expect(find.text('مركز الدعم'), findsOneWidget);
    expect(find.text('الوصول للتطبيق'), findsOneWidget);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('settings fit ($tag)', (tester) async {
          _size(tester, width, 2000);
          await tester.pumpWidget(
            _host(_Repo(maintenance: true), language: language, dark: dark),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
