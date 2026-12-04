import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/child_header.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/learn_screen.dart';

Widget _host(Widget screen, {String language = 'en'}) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
      locale: Locale(language),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => screen),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester, Widget screen,
    {Size size = const Size(390, 844), String language = 'en'}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Start from a clean navigator when a test opens several pages in a row.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(_host(screen, language: language));
  await tester.pumpAndSettle();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('each category page shows its own name, not the greeting',
      (tester) async {
    final pages = <Widget, List<String>>{
      const EducationalScreen(): ['Educational', "Let's learn something new!"],
      const BehavioralScreen(): [
        'Behavioral',
        "Let's practice kindness today!"
      ],
      const SkillfulScreen(): ['Skillful', "Let's create something fun!"],
      const EntertainingScreen(): [
        'Entertaining',
        'I found something fun for you!'
      ],
    };
    for (final entry in pages.entries) {
      await _open(tester, entry.key);
      for (final text in entry.value) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.byType(ChildHeader), findsNothing);
      expect(find.byType(KwPressable), findsWidgets);
    }
  });

  testWidgets('the back button returns to the previous page', (tester) async {
    await _open(tester, const EducationalScreen(), language: 'ar');
    expect(find.text('التعليمي'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('التعليمي'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('picture cards stay card-sized on a wide screen', (tester) async {
    await _open(tester, const EntertainingScreen(),
        size: const Size(1280, 800));
    final cards = find.byType(KwPressable);
    expect(tester.getSize(cards.first).width, lessThanOrEqualTo(180));
    // More than two share the first row.
    final firstTop = tester.getTopLeft(cards.first).dy;
    final inFirstRow = [
      for (var i = 0; i < cards.evaluate().length; i++)
        if (tester.getTopLeft(cards.at(i)).dy == firstTop) i,
    ];
    expect(inFirstRow.length, greaterThan(2));
  });

  testWidgets('skill rows do not overflow with very large system text',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, const SkillfulScreen());
    expect(tester.takeException(), isNull);
    expect(find.text('Skillful'), findsOneWidget);
  });

  testWidgets('skill rows are not stretched across a wide screen',
      (tester) async {
    await _open(tester, const SkillfulScreen(), size: const Size(1280, 800));
    final row = find.byType(KwPressable).first;
    expect(
      tester.getSize(row).width,
      lessThanOrEqualTo(AppBreakpoints.contentMaxWidth),
    );
  });
}
