import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_support_ticket.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_control_center_panel.dart';
import 'package:kinder_world/features/admin/support/admin_support_tickets_screen.dart';
import 'package:logger/logger.dart';

class _Storage extends SecureStorage {
  @override
  Future<String?> getAuthToken() async => null;

  @override
  Future<String?> getUserRole() async => null;

  @override
  Future<String?> getChildSession() async => null;
}

final _list = [
  {
    'id': 11,
    'subject': 'I cannot add a child to my account after signing up today',
    'status': 'open',
    'category': 'technical_issue',
    'email': 'hana.ahmed.family.account@example.com',
    'created_at': '2026-11-17T08:00:00Z',
  },
  {
    'id': 12,
    'subject': 'Billing',
    'status': 'in_progress',
    'category': 'billing_issue',
    'email': 'omar@example.com',
    'reply_count': 2,
    'preview': 'Can I switch from monthly to yearly?',
  },
];

/// Answers in the shape the API really sends.
class _Repo extends AdminManagementRepository {
  _Repo({this.empty = false})
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final bool empty;
  final opened = <int>[];

  @override
  Future<AdminPagedResponse<AdminSupportTicket>> fetchSupportTickets({
    String status = '',
    String category = '',
    int page = 1,
  }) async {
    final items = empty
        ? <AdminSupportTicket>[]
        : [for (final json in _list) AdminSupportTicket.fromJson(json)];
    return AdminPagedResponse(
      items: items,
      pagination: {'page': 1, 'total_pages': 1, 'total': items.length},
    );
  }

  @override
  Future<AdminSupportTicket> fetchSupportTicketDetail(int ticketId) async {
    opened.add(ticketId);
    return AdminSupportTicket.fromJson({
      ..._list.firstWhere((t) => t['id'] == ticketId),
      'requester': {'name': 'Hana Ahmed', 'email': 'hana@example.com'},
      'updated_at': '2026-11-17T09:10:00Z',
      'thread': [
        {
          'id': 1,
          'author_type': 'user',
          'author': {'email': 'hana@example.com'},
          'message': 'The add child button shows an error.',
          'created_at': '2026-11-17T08:00:00Z',
        },
        {
          'id': 2,
          'author_type': 'admin',
          'message': 'Could you send a screenshot of the error?',
          'created_at': '2026-11-17T09:10:00Z',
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
  permissions: ['admin.support.view'],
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
      home: const Scaffold(body: AdminSupportTicketsScreen()),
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
  testWidgets('details: labelled facts, no dash, no repeated panel',
      (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(_Repo()));
    await _settle(tester);

    expect(find.byType(AdminControlCenterPanel), findsNothing);
    expect(find.text('Refresh'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Not assigned yet'), findsOneWidget);
    expect(find.text('Hana Ahmed\nhana@example.com'), findsOneWidget);
    // A team reply without an email still has an author.
    expect(find.text('Support team'), findsOneWidget);
  });

  testWidgets('dates follow the page language', (tester) async {
    _size(tester, 1280, 1600);
    await tester.pumpWidget(_host(_Repo(), language: 'ar'));
    await _settle(tester);
    expect(find.textContaining('Nov'), findsNothing);
    expect(find.text('لم تُسنَد بعد'), findsOneWidget);
  });

  testWidgets('tapping another ticket opens it', (tester) async {
    _size(tester, 390, 2400);
    final repo = _Repo();
    await tester.pumpWidget(_host(repo));
    await _settle(tester);

    await tester.tap(find.text('Billing').first);
    await _settle(tester);
    expect(repo.opened.last, 12);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no tickets: one empty state, no pager', (tester) async {
    _size(tester, 390, 1400);
    await tester.pumpWidget(_host(_Repo(empty: true)));
    await _settle(tester);
    expect(find.byIcon(Icons.support_agent_outlined), findsOneWidget);
    expect(find.byIcon(Icons.inbox_outlined), findsNothing);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('support fits ($tag)', (tester) async {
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
