import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_analytics_overview.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/reports/admin_analytics_screen.dart';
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

/// Answers in the shape the API really sends ("Nov 16" labels included).
class _Repo extends AdminManagementRepository {
  _Repo()
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final ranges = <String>[];

  @override
  Future<AdminAnalyticsOverview> fetchAnalyticsOverview() async =>
      AdminAnalyticsOverview.fromJson({
        'kpis': {
          'total_users': 1280,
          'active_children': 64,
          'open_tickets': 3,
          'activities_today': 212,
        },
        'subscriptions_summary': {
          'by_plan': {'FREE': 90, 'PREMIUM': 38},
          'paid_total': 38,
          'free_total': 90,
        },
        'recent_tickets': [
          {
            'subject': 'I cannot add a child to my account after signing up',
            'status': 'open',
            'email': 'hana.ahmed.family.account@example.com',
          },
          {'subject': 'Billing', 'status': 'in_progress', 'email': ''},
        ],
      });

  @override
  Future<AdminAnalyticsUsage> fetchAnalyticsUsage(String range) async {
    ranges.add(range);
    final days = range == 'month' ? 30 : 7;
    final start = DateTime(2026, 10, 24);
    return AdminAnalyticsUsage.fromJson({
      'range': range,
      'points': [
        for (var i = 0; i < days; i++)
          {
            'date': start
                .add(Duration(days: i))
                .toIso8601String()
                .substring(0, 10),
            'label': 'Nov ${i + 1}',
            'users': i % 5,
            'children': i % 3,
            'activities': 20 + i * 3,
            'tickets': i % 2,
          },
      ],
    });
  }
}

const _admin = AdminUser(
  id: 1,
  email: 'admin@kinderworld.app',
  name: 'Alaa',
  isActive: true,
  roles: ['super_admin'],
  permissions: ['admin.analytics.view'],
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
      home: const Scaffold(body: AdminAnalyticsScreen()),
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
  testWidgets('chart axis shows whole day numbers, the span is in the title',
      (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(_Repo()));
    await _settle(tester);

    expect(find.textContaining('Nov'), findsNothing); // server labels unused
    for (final day in ['24', '25', '26', '27', '28', '29', '30']) {
      expect(find.text(day), findsOneWidget, reason: day);
    }
    expect(find.text('Oct 24 – Oct 30'), findsOneWidget);
    expect(find.byType(Tooltip), findsWidgets);
  });

  testWidgets('raw keys are translated, the duplicate panel is gone',
      (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(_Repo(), language: 'ar'));
    await _settle(tester);

    expect(find.byType(AdminControlCenterPanel), findsNothing);
    for (final raw in ['FREE', 'PREMIUM', 'open', 'in_progress']) {
      expect(find.text(raw), findsNothing, reason: raw);
    }
    expect(find.textContaining('آ·'), findsNothing);
  });

  testWidgets('switching to a month reloads the chart', (tester) async {
    _size(tester, 390, 2400);
    final repo = _Repo();
    await tester.pumpWidget(_host(repo));
    await _settle(tester);

    await tester.tap(find.text('Month'));
    await _settle(tester);
    expect(repo.ranges, ['week', 'month']);
    expect(tester.takeException(), isNull);
    // 30 days do not fit a phone; the chart scrolls instead of squeezing.
    expect(find.text('20'), findsWidgets);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('analytics fits ($tag)', (tester) async {
          _size(tester, width, 2400);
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
