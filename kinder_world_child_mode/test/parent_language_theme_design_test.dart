import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/language_screen.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/theme_screen.dart';

import 'test_shared_preferences.dart';

Future<Widget> _host(
  Widget page, {
  String language = 'en',
  bool dark = false,
}) async {
  final overrides =
      await createSharedPreferencesOverrides({'app_locale': language});
  return ProviderScope(
    overrides: overrides,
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
      home: page,
    ),
  );
}

void main() {
  testWidgets('language rows are buttons and only one is picked',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(await _host(const ParentLanguageScreen()));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsOneWidget);
    final picked = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.selected == true,
    );
    expect(picked, findsOneWidget);
    handle.dispose();
  });

  testWidgets('theme mode buttons report their picked state', (tester) async {
    await tester.pumpWidget(await _host(const ParentThemeScreen()));
    await tester.pumpAndSettle();

    final selected = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.selected == true,
    );
    // One mode and one palette are picked.
    expect(selected, findsNWidgets(2));
  });

  for (final page in <String, Widget>{
    'language': const ParentLanguageScreen(),
    'theme': const ParentThemeScreen(),
  }.entries) {
    testWidgets('${page.key} keeps to a 720 column on a wide screen',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(await _host(page.value));
      await tester.pumpAndSettle();

      final scrollable = find.byType(Material).evaluate().map(
            (e) => (e.renderObject as RenderBox?)?.size.width ?? 0,
          );
      // No card or row is wider than the reading column.
      expect(
        scrollable.where((w) => w > 720 && w < 1280),
        isEmpty,
      );
    });

    for (final language in ['en', 'ar']) {
      for (final dark in [false, true]) {
        testWidgets('${page.key} fits a phone ($language, dark: $dark)',
            (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            await _host(page.value, language: language, dark: dark),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
