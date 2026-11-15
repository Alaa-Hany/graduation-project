import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/achievement.dart' as gam;
import 'package:kinder_world/core/models/child_profile.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/gamification_provider.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/profile/achievements_screen.dart';

final _child = ChildProfile(
  id: 'child-1',
  name: 'Lina',
  age: 7,
  avatar: 'avatar_1',
  interests: const [],
  level: 3,
  xp: 2450,
  streak: 5,
  favorites: const [],
  parentId: 'parent-1',
  picturePassword: const ['cat', 'dog', 'apple'],
  createdAt: DateTime(2025, 1, 1),
  updatedAt: DateTime(2025, 1, 2),
  totalTimeSpent: 25,
  activitiesCompleted: 9,
  avatarPath: '',
);

gam.GamificationState _state() {
  final achievements = [
    for (final (i, a) in gam.AchievementCatalog.all.indexed)
      i < 3
          ? a.copyWith(isUnlocked: true, unlockedAt: DateTime(2026, 11, 2 + i))
          : a,
  ];
  final badges = [
    for (final (i, b) in gam.AchievementCatalog.allBadges.indexed)
      i < 2 ? b.copyWith(isEarned: true, earnedAt: DateTime(2026, 11, 2)) : b,
  ];
  return gam.GamificationState(
    childId: 'child-1',
    totalXP: 2450,
    level: 3,
    streak: 5,
    achievements: achievements,
    badges: badges,
    activitiesCompleted: 9,
  );
}

Widget _host({required bool dark, required Locale locale}) {
  return ProviderScope(
    overrides: [
      currentChildProvider.overrideWithValue(_child),
      currentGamificationStateProvider.overrideWith((ref) => _state()),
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
      home: const AchievementsScreen(),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Size size,
    {bool dark = false, Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(dark: dark, locale: locale));
  await tester.pumpAndSettle();
}

void main() {
  for (final dark in [false, true]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        testWidgets(
            'achievements: shared frame, no overflow '
            '(${dark ? 'dark' : 'light'}, ${locale.languageCode}, '
            '${size.width.toInt()})', (tester) async {
          await _pump(tester, size, dark: dark, locale: locale);

          expect(tester.takeException(), isNull);
          expect(find.byType(ChildSkyPage), findsOneWidget);
          expect(find.byType(ChildPageHeader), findsOneWidget);
          expect(find.byType(AppBar), findsNothing);
          expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        });
      }
    }
  }

  testWidgets('numbers carry their names instead of short symbols',
      (tester) async {
    await _pump(tester, const Size(390, 844));

    expect(find.text('Level 3'), findsOneWidget);
    expect(find.text('2450'), findsOneWidget);
    expect(find.text('XP'), findsOneWidget);
    expect(find.text('Achievements'), findsWidgets);
    expect(find.text('Badges'), findsWidgets);
    expect(find.text('Streak: 5 days'), findsOneWidget);
    // The old bar showed "Lv 3" and "5d".
    expect(find.text('Lv 3'), findsNothing);
    expect(find.text('5d'), findsNothing);
  });

  testWidgets('unlock date uses the month name and Western digits',
      (tester) async {
    await _pump(tester, const Size(390, 844), locale: const Locale('ar'));

    final date = find.textContaining('2 نوفمبر 2026');
    await tester.scrollUntilVisible(date, 200,
        scrollable: find.byType(Scrollable).first);
    expect(date, findsWidgets);
    expect(find.textContaining('٢'), findsNothing);
  });

  testWidgets('badge names may use two lines and every badge is shown',
      (tester) async {
    await _pump(tester, const Size(390, 844));

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AchievementsScreen)),
    )!;
    for (final badge in gam.AchievementCatalog.allBadges) {
      final name = find.text(l10n.badgeName(badge.nameKey));
      await tester.scrollUntilVisible(name.first, 200,
          scrollable: find.byType(Scrollable).first);
      final text = tester.widget<Text>(name.first);
      expect(text.maxLines, 2);
    }
  });

  testWidgets('no saved badges: the whole set shows locked, not 0/0',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = _state();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentChildProvider.overrideWithValue(_child),
          currentGamificationStateProvider.overrideWith(
            (ref) => gam.GamificationState(
              childId: s.childId,
              totalXP: s.totalXP,
              level: s.level,
              streak: s.streak,
              achievements: s.achievements,
              badges: const [],
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: [Locale('en'), Locale('ar')],
          home: AchievementsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0/0'), findsNothing);
    expect(
      find.text('0/${gam.AchievementCatalog.allBadges.length}'),
      findsOneWidget,
    );
  });

  testWidgets('achievements sit two to a row on a wide screen',
      (tester) async {
    await _pump(tester, const Size(1280, 800));

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AchievementsScreen)),
    )!;
    final all = gam.AchievementCatalog.all;
    final first = find.text(l10n.achievementTitle(all[0].titleKey));
    final second = find.text(l10n.achievementTitle(all[1].titleKey));
    await tester.scrollUntilVisible(first, 200,
        scrollable: find.byType(Scrollable).first);
    expect(
      tester.getTopLeft(first).dy,
      moreOrLessEquals(tester.getTopLeft(second).dy),
    );
  });
}
