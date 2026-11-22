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
import 'package:kinder_world/features/admin/subscriptions/admin_subscriptions_screen.dart';
import 'package:logger/logger.dart';

class _Storage extends SecureStorage {
  @override
  Future<String?> getAuthToken() async => null;

  @override
  Future<String?> getUserRole() async => null;

  @override
  Future<String?> getChildSession() async => null;
}

final _list = <Map<String, dynamic>>[
  {
    'id': 1,
    'email': 'hana.ahmed.family.account@example.com',
    'name': 'Hana Ahmed Abdelrahman Mostafa',
    'plan': 'PREMIUM',
    'status': 'active',
    'child_count': 2,
    'payment_method_count': 1,
    'features': {
      'advanced_reports': true,
      'ai_insights': true,
      'family_dashboard': false,
    },
    'lifecycle': {
      'current_plan_id': 'PREMIUM',
      'status': 'active',
      'started_at': '2026-10-01T10:00:00Z',
      'expires_at': '2026-12-01T10:00:00Z',
      'will_renew': true,
      'last_payment_status': 'succeeded',
      'provider': 'stripe',
    },
    'history_summary': {
      'event_count': 2,
      'billing_transaction_count': 1,
      'payment_attempt_count': 1,
    },
    'recent_events': [
      {
        'id': 1,
        'event_type': 'upgraded',
        'previous_plan_id': 'FREE',
        'plan_id': 'PREMIUM',
        'status': 'active',
        'source': 'admin_override',
        'occurred_at': '2026-10-01T10:00:00Z',
      },
      {
        'id': 2,
        'event_type': 'subscription.something_new',
        'plan_id': 'PREMIUM',
        'status': 'active',
        'source': 'stripe',
        'occurred_at': '2026-11-01T10:00:00Z',
      },
    ],
    'billing_history': [
      {
        'id': 1,
        'plan_id': 'PREMIUM',
        'transaction_type': 'charge',
        'amount_cents': 999,
        'currency': 'usd',
        'status': 'succeeded',
        'effective_at': '2026-11-01T10:00:00Z',
      },
    ],
    'payment_attempts': [
      {
        'id': 1,
        'plan_id': 'PREMIUM',
        'attempt_type': 'renewal',
        'status': 'failed',
        'amount_cents': 999,
        'currency': 'USD',
        'requested_at': '2026-11-15T10:00:00Z',
      },
    ],
    'created_at': '2026-09-12T08:00:00Z',
  },
  {
    'id': 2,
    'email': 'omar@example.com',
    'name': '',
    'plan': 'FREE',
    'status': 'free',
    'child_count': 1,
  },
  {
    'id': 3,
    'email': 'sara@example.com',
    'name': 'Sara',
    'plan': 'PREMIUM',
    'status': 'past_due',
    'child_count': 3,
  },
];

class _Repo extends AdminManagementRepository {
  _Repo({this.empty = false})
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final bool empty;
  final opened = <int>[];

  @override
  Future<AdminPagedResponse<AdminSubscriptionRecord>> fetchSubscriptions({
    String search = '',
    String status = '',
    String plan = '',
    int page = 1,
  }) async {
    final items = empty
        ? <AdminSubscriptionRecord>[]
        : [for (final json in _list) AdminSubscriptionRecord.fromJson(json)];
    return AdminPagedResponse(
      items: items,
      pagination: {'page': 1, 'total_pages': 1, 'total': items.length},
    );
  }

  @override
  Future<AdminSubscriptionRecord> fetchSubscriptionDetail(int id) async {
    opened.add(id);
    return AdminSubscriptionRecord.fromJson(
        _list.firstWhere((s) => s['id'] == id));
  }
}

const _admin = AdminUser(
  id: 1,
  email: 'admin@kinderworld.app',
  name: 'Alaa',
  isActive: true,
  roles: ['super_admin'],
  permissions: ['admin.subscription.view', 'admin.subscription.override'],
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
      home: const Scaffold(body: AdminSubscriptionsScreen()),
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
  testWidgets('labels are readable, not raw keys', (tester) async {
    _size(tester, 1280, 2000);
    await tester.pumpWidget(_host(_Repo()));
    await _settle(tester);

    expect(find.text('Refresh'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    // Status pills in the list, not "active" / "past_due".
    expect(find.text('Payment overdue'), findsOneWidget);
    expect(find.text('past_due'), findsNothing);
    expect(find.textContaining('Lifecycle'), findsNothing);
    // Features: enabled ones only, by name.
    expect(find.text('Advanced reports'), findsOneWidget);
    expect(find.text('Family dashboard'), findsNothing);
    expect(find.text('advanced_reports'), findsNothing);
    // Events: a known type, an admin source, an unknown type.
    expect(find.text('Plan changed'), findsOneWidget);
    expect(find.text('Free → Premium'), findsOneWidget);
    expect(find.text('By an admin'), findsOneWidget);
    expect(find.text('Subscription update'), findsOneWidget);
    // Money as money.
    expect(find.text(r'$9.99'), findsNWidgets(2));
    expect(find.text('Renews on'), findsOneWidget);
  });

  testWidgets('Arabic dates and labels', (tester) async {
    _size(tester, 1280, 2000);
    await tester.pumpWidget(_host(_Repo(), language: 'ar'));
    await _settle(tester);
    expect(find.textContaining('Nov'), findsNothing);
    expect(find.text('تحديث'), findsOneWidget);
    expect(find.text('متأخر في الدفع'), findsOneWidget);
  });

  testWidgets('tapping another row opens it', (tester) async {
    _size(tester, 390, 2400);
    final repo = _Repo();
    await tester.pumpWidget(_host(repo));
    await _settle(tester);

    await tester.tap(find.text('omar@example.com').first);
    await _settle(tester);
    expect(repo.opened.last, 2);
    expect(find.text('No billing activity yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no subscriptions: one empty state, no pager', (tester) async {
    _size(tester, 390, 1400);
    await tester.pumpWidget(_host(_Repo(empty: true)));
    await _settle(tester);
    expect(find.byIcon(Icons.subscriptions_outlined), findsOneWidget);
    expect(find.text('Previous'), findsNothing);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('subscriptions fit ($tag)', (tester) async {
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
