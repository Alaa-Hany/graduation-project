import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/learn_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(
  WidgetTester tester,
  int game, {
  Size size = const Size(390, 844),
  bool dark = false,
  String lang = 'ar',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: dark
            ? AppTheme.darkTheme(palette: ThemePalettes.defaultPalette)
            : AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
        locale: Locale(lang),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: arcadeGameScreenForTesting(game),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

/// The games run a timer; replace the tree so it is disposed.
Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final dark in [false, true]) {
    for (final lang in ['en', 'ar']) {
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        testWidgets(
            'every arcade game fits on the sky page '
            '(${dark ? 'dark' : 'light'}, $lang, ${size.width.toInt()})',
            (tester) async {
          for (var game = 0; game < 6; game++) {
            await _pump(tester, game, size: size, dark: dark, lang: lang);
            expect(tester.takeException(), isNull, reason: 'game $game');
            expect(find.byType(ChildSkyPage), findsOneWidget);
            expect(find.byType(ChoiceChip), findsNothing);
            expect(find.byType(FilledButton), findsNothing);
          }
          await _dispose(tester);
        });
      }
    }
  }

  testWidgets('level tiles: Arabic names, level 1 open, the rest locked',
      (tester) async {
    await _pump(tester, 0);

    expect(find.text('L1'), findsNothing);
    expect(find.bySemanticsLabel('المستوى 1'), findsOneWidget);
    expect(find.bySemanticsLabel('المستوى 2، مقفول'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(4));
    await _dispose(tester);
  });

  testWidgets('the game name is shown once, in the header', (tester) async {
    await _pump(tester, 2);

    expect(find.text('فرقعة البالونات'), findsOneWidget);
    expect(find.text('فرقع البالونات قبل أن تختفي.'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('turtle run jumps with a sticker button', (tester) async {
    await _pump(tester, 3);

    expect(find.widgetWithText(StickerButton, 'اقفز'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('losing speaks to the child in the masculine form',
      (tester) async {
    await _pump(tester, 2);
    // Balloons: with no taps three balloons float away, which ends the round.
    for (var i = 0;
        i < 400 && find.byType(AlertDialog).evaluate().isEmpty;
        i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('الجولة انتهت. أعد المحاولة.'), findsOneWidget);
    expect(find.textContaining('أعيدي'), findsNothing);
    expect(find.widgetWithText(StickerButton, 'إعادة'), findsOneWidget);
    await _dispose(tester);
  });
}
