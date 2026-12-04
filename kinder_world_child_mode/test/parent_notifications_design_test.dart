import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/user.dart';
import 'package:kinder_world/core/providers/auth_controller.dart';
import 'package:kinder_world/core/providers/plan_provider.dart';
import 'package:kinder_world/core/subscription/plan_info.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/parent_mode/notifications/parent_notification_entry.dart';
import 'package:kinder_world/features/parent_mode/notifications/parent_notification_service.dart';
import 'package:kinder_world/features/parent_mode/notifications/parent_notifications_screen.dart';

class _FakeNotifications implements ParentNotificationService {
  _FakeNotifications(this.read);

  final Set<String> read;

  ParentNotificationEntry _entry(String id, Duration ago) =>
      ParentNotificationEntry(
        id: id,
        type: 'LESSON_COMPLETED',
        title: 'Title $id',
        body: 'Body $id',
        createdAt: DateTime.now().subtract(ago),
        isRead: read.contains(id),
        isRemote: false,
      );

  @override
  Future<List<ParentNotificationEntry>> loadNotifications({
    required String parentId,
    required AppLocalizations l10n,
  }) async =>
      [
        _entry('a', const Duration(minutes: 25)),
        _entry('b', const Duration(hours: 2)),
        _entry('c', const Duration(days: 1, hours: 1)),
        _entry('d', const Duration(days: 3, hours: 1)),
      ];

  @override
  Future<void> markAllRead(List<ParentNotificationEntry> entries) async =>
      read.addAll(entries.map((e) => e.id));

  @override
  Future<void> markRead(ParentNotificationEntry entry) async =>
      read.add(entry.id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host({
  String language = 'en',
  bool dark = false,
  Set<String>? read,
  PlanTier tier = PlanTier.familyPlus,
}) {
  return ProviderScope(
    overrides: [
      parentNotificationServiceProvider
          .overrideWithValue(_FakeNotifications(read ?? {'c', 'd'})),
      currentUserProvider.overrideWithValue(
        User(
          id: 'p1',
          email: 'p@example.com',
          role: 'parent',
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
          isActive: true,
        ),
      ),
      planInfoProvider.overrideWith((ref) async => PlanInfo.fromTier(tier)),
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
      home: const ParentNotificationsScreen(),
    ),
  );
}

void main() {
  testWidgets('times are counted the Arabic way', (tester) async {
    await tester.pumpWidget(_host(language: 'ar'));
    await tester.pumpAndSettle();

    expect(find.text('منذ 25 دقيقة'), findsOneWidget);
    expect(find.text('منذ ساعتين'), findsOneWidget);
    expect(find.text('أمس'), findsOneWidget);
    expect(find.text('منذ 3 أيام'), findsOneWidget);
    expect(find.textContaining('min'), findsNothing);
  });

  testWidgets('mark all read shows only while something is unread',
      (tester) async {
    final read = <String>{'c', 'd'};
    await tester.pumpWidget(_host(read: read));
    await tester.pumpAndSettle();

    expect(find.text('Mark All Read'), findsOneWidget);
    await tester.tap(find.text('Mark All Read'));
    await tester.pumpAndSettle();
    expect(read, containsAll(['a', 'b', 'c', 'd']));
    expect(find.text('Mark All Read'), findsNothing);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      testWidgets('fits a phone ($language, dark: $dark)', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _host(language: language, dark: dark, tier: PlanTier.free),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('cards keep to a 720 column on a wide screen', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    final card = tester.getRect(
      find.ancestor(of: find.text('Title a'), matching: find.byType(Material))
          .first,
    );
    expect(card.width, lessThanOrEqualTo(720));
  });
}
