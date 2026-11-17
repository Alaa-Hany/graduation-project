import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/child_profile.dart';
import 'package:kinder_world/core/models/privacy_settings.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/parent_mode/notifications/parent_notification_entry.dart';
import 'package:kinder_world/features/parent_mode/safety/safety_dashboard_screen.dart';
import 'package:kinder_world/features/parent_mode/safety/safety_dashboard_service.dart';

final _snapshot = SafetyDashboardSnapshot(
  children: [
    ChildProfile(
      id: 'child-1',
      name: 'Dana',
      age: 8,
      avatar: 'assets/images/avatars/av1.png',
      interests: const [],
      level: 2,
      xp: 200,
      streak: 3,
      favorites: const [],
      parentId: 'parent-1',
      picturePassword: const ['cat', 'dog', 'apple'],
      createdAt: DateTime(2025, 1, 1),
      updatedAt: DateTime(2025, 1, 2),
      totalTimeSpent: 90,
      activitiesCompleted: 6,
    ),
  ],
  controls: SafetyControlsSummary.defaults(),
  privacySettings: const PrivacySettings(
    analyticsEnabled: true,
    personalizedRecommendations: true,
    dataCollectionOptOut: false,
  ),
  notifications: [
    ParentNotificationEntry(
      id: 'alert-1',
      type: 'SCREEN_TIME_LIMIT',
      title: 'Screen time alert',
      body: 'Dana reached the daily limit',
      createdAt: DateTime(2026, 3, 12, 10),
      isRead: false,
      isRemote: false,
    ),
  ],
  supportTickets: const [],
  hasParentPin: true,
  weeklyScreenTimeMinutes: 340,
  todayScreenTimeMinutes: 45,
  lastActivity: null,
);

Widget _host({String language = 'en', bool dark = false}) {
  return ProviderScope(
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
      home: SafetyDashboardScreen(initialSnapshot: _snapshot),
    ),
  );
}

void main() {
  testWidgets('times read in Arabic and alerts hide their type id',
      (tester) async {
    tester.view.physicalSize = const Size(390, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(language: 'ar'));
    await tester.pumpAndSettle();

    expect(find.text('45 د'), findsOneWidget);
    expect(find.text('5 س 40 د'), findsOneWidget);
    expect(find.textContaining('يوميًا'), findsOneWidget);
    expect(find.textContaining(RegExp(r'\d+[hm]\b|h/day| min')), findsNothing);
    expect(find.textContaining('SCREEN'), findsNothing);
    expect(find.text('Screen time alert'), findsOneWidget);
  });

  testWidgets('quick actions are rows with a chevron', (tester) async {
    tester.view.physicalSize = const Size(390, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(5));
    expect(find.byType(FilledButton), findsNothing);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      testWidgets('fits a phone ($language, dark: $dark)', (tester) async {
        tester.view.physicalSize = const Size(390, 3200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_host(language: language, dark: dark));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('stat cards sit four in a row on a wide screen',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    final first = tester.getTopLeft(find.text('45 min'));
    final last = tester.getTopLeft(find.text('0').first);
    expect(first.dy, closeTo(last.dy, 1));
    // The reading column is capped at 720 wide.
    final card = tester.getRect(find.text('Screen time alert'));
    expect(card.left, greaterThanOrEqualTo((1280 - 720) / 2));
  });
}
