import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/repositories/gamification_repository.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/store/reward_store_screen.dart';
import 'package:logger/logger.dart';

import 'support/test_harness.dart';

Widget _host({required bool dark, required Locale locale}) {
  final box = Hive.box<dynamic>('gamification_data');
  final gamRepo = GamificationRepository(gamificationBox: box, logger: Logger());
  return ProviderScope(
    overrides: [
      currentChildProvider.overrideWithValue(null),
      // The real provider also backs changes up to the server; the screen
      // only needs the local store.
      rewardStoreProvider.overrideWith(
        (ref) => RewardStoreNotifier(box, 'guest', gamRepo),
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
      home: const RewardStoreScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await TestHarness.ensureHiveReady(
        boxes: const <String>['gamification_data']);
  });

  setUp(() async {
    final box = Hive.box<dynamic>('gamification_data');
    await box.clear();
    await box.put('gam_coins_guest', 5);
  });

  for (final dark in [false, true]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
          'store has the shared header, a back button and readable coins '
          '(${dark ? 'dark' : 'light'}, ${locale.languageCode})',
          (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.runAsync(() async {
          await tester.pumpWidget(_host(dark: dark, locale: locale));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(ChildPageHeader), findsOneWidget);
        expect(find.byType(ChildSkyBackground), findsOneWidget);
        expect(find.byType(AppBar), findsNothing);
        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        // The coin balance, and no "?" placeholder in the filters.
        expect(find.text('5'), findsWidgets);
        expect(find.textContaining('?'), findsNothing);
        expect(find.byIcon(Icons.apps_rounded), findsOneWidget);
      });
    }
  }

  testWidgets('filter shows only the chosen kind; buying takes the coins',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await tester
          .pumpWidget(_host(dark: false, locale: const Locale('en')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('Robot'), findsOneWidget);
    // A screen reader hears the kind too, not only the emoji.
    expect(
      find.byWidgetPredicate(
        (w) => w is Text && w.semanticsLabel == 'Robot, Avatar',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Frame'));
    await tester.pumpAndSettle();
    expect(find.text('Robot'), findsNothing);
    expect(find.text('Rainbow'), findsOneWidget);

    // Rainbow costs 3 of the 5 coins.
    await tester.runAsync(() async {
      await tester.tap(find.text('Redeem').first);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('2'), findsWidgets);
    expect(find.text('Equip'), findsOneWidget);

    // Equipping shows the item in the strip above the filters; the other
    // frames now cost more than the 2 coins left.
    await tester.tap(find.text('Equip'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Unequip'), findsOneWidget);
    expect(find.textContaining('Rainbow'), findsNWidgets(2));
    expect(find.text('Need more coins'), findsWidgets);
  });
}
