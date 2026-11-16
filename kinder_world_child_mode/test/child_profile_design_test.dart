import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/achievement.dart' as gam;
import 'package:kinder_world/core/models/child_profile.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/gamification_provider.dart';
import 'package:kinder_world/core/providers/progress_controller.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/profile/child_profile_overview_screen.dart';

ChildProfile _child({List<String> interests = const ['Math', 'Art']}) =>
    ChildProfile(
      id: 'child-1',
      name: 'Omar',
      age: 8,
      avatar: 'avatar_1',
      interests: interests,
      level: 3,
      xp: 2450,
      streak: 5,
      favorites: const [],
      parentId: 'parent-1',
      picturePassword: const ['cat', 'dog', 'apple'],
      createdAt: DateTime(2025, 1, 1),
      updatedAt: DateTime(2025, 1, 2),
      totalTimeSpent: 25,
      activitiesCompleted: 14,
      avatarPath: '',
    );

Widget _host({
  required bool dark,
  required Locale locale,
  ChildProfile? child,
  bool noChild = false,
}) {
  return ProviderScope(
    overrides: [
      currentChildProvider
          .overrideWithValue(noChild ? null : child ?? _child()),
      currentChildIdProvider.overrideWithValue(noChild ? null : 'child-1'),
      childLoadingProvider.overrideWithValue(false),
      childErrorProvider.overrideWithValue(null),
      currentChildTodayProgressProvider.overrideWith((ref) async => const []),
      weeklySummaryProvider.overrideWith(
        (ref, id) async => {'totalActivities': 6},
      ),
      currentGamificationStateProvider.overrideWith(
        (ref) => const gam.GamificationState(
          childId: 'child-1',
          totalXP: 2450,
          level: 3,
          streak: 5,
          achievements: [],
          badges: [],
          activitiesCompleted: 14,
        ),
      ),
    ],
    child: MaterialApp(
      theme: dark
          ? AppTheme.darkTheme(palette: ThemePalettes.defaultPalette)
          : AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: const ChildProfileOverviewScreen(),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  bool dark = false,
  Locale locale = const Locale('en'),
  ChildProfile? child,
  bool noChild = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _host(dark: dark, locale: locale, child: child, noChild: noChild),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final dark in [false, true]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        testWidgets(
            'profile: sky page, sticker cards, no overflow '
            '(${dark ? 'dark' : 'light'}, ${locale.languageCode}, '
            '${size.width.toInt()})', (tester) async {
          await _pump(tester, size, dark: dark, locale: locale);

          expect(tester.takeException(), isNull);
          expect(find.byType(ChildSkyPage), findsOneWidget);
          expect(find.byType(ChildPageHeader), findsOneWidget);
          expect(find.byType(AppBar), findsNothing);
          expect(find.byType(ElevatedButton), findsNothing);
          expect(find.byType(OutlinedButton), findsNothing);
          expect(find.byType(StickerCard), findsWidgets);
        });
      }
    }
  }

  testWidgets('the three numbers sit in one row on a phone', (tester) async {
    await _pump(tester, const Size(390, 844));

    final xp = tester.getCenter(find.text('2450'));
    final streak = tester.getCenter(find.text('5'));
    final activities = tester.getCenter(find.text('14'));
    expect(xp.dy, moreOrLessEquals(streak.dy));
    expect(xp.dy, moreOrLessEquals(activities.dy));
  });

  testWidgets('goal counts read "6 / 10" in Arabic, not flipped',
      (tester) async {
    await _pump(tester, const Size(390, 844), locale: const Locale('ar'));

    final count = find.text('6 / 10');
    expect(count, findsOneWidget);
    expect(
      Directionality.of(tester.element(count)),
      TextDirection.ltr,
    );
    // The level card counts the XP inside the current level.
    expect(find.text('450 / 1000'), findsOneWidget);
  });

  testWidgets('level text says how much XP is left, in Arabic', (tester) async {
    await _pump(tester, const Size(390, 844), locale: const Locale('ar'));

    expect(find.textContaining('للوصول إلى المستوى 4'), findsOneWidget);
    expect(find.textContaining('XP to next level'), findsNothing);
  });

  testWidgets('no interests: the card is left out', (tester) async {
    await _pump(tester, const Size(390, 844), child: _child(interests: []));

    expect(find.text('Your Interests'), findsNothing);
    expect(find.text('No recent activities'), findsNothing);
  });

  testWidgets('the four doors are buttons with their names', (tester) async {
    await _pump(tester, const Size(390, 844), locale: const Locale('ar'));
    final handle = tester.ensureSemantics();

    for (final label in const [
      'عرض كل الإنجازات',
      'متجر المكافآت',
      'المستويات',
      'الإعدادات',
    ]) {
      final door = find.bySemanticsLabel(label);
      await tester.scrollUntilVisible(door, 200,
          scrollable: find.byType(Scrollable).first);
      expect(door, findsOneWidget);
      expect(
        tester.getSemantics(door),
        containsSemantics(
          label: label,
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('four doors share one row on a wide screen', (tester) async {
    await _pump(tester, const Size(1280, 800));

    final settings = find.text('Settings');
    await tester.scrollUntilVisible(settings, 200,
        scrollable: find.byType(Scrollable).first);
    expect(
      tester.getCenter(settings).dy,
      moreOrLessEquals(tester.getCenter(find.text('Levels').last).dy),
    );
  });

  testWidgets('no child: mascot and a login button on the sky page',
      (tester) async {
    await _pump(tester, const Size(390, 844), noChild: true);

    expect(find.byType(ChildSkyPage), findsOneWidget);
    expect(find.byType(KwMascot), findsOneWidget);
    expect(find.byType(StickerButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
