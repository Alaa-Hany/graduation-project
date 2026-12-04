import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/system_pages/error_screen.dart';

const _rawRouterError =
    'GoException: no routes for location: /child/learn/dinos';

Widget _host(
  Widget screen, {
  String language = 'en',
  bool dark = false,
}) {
  final router = GoRouter(
    initialLocation: '/page',
    routes: [GoRoute(path: '/page', builder: (_, __) => screen)],
  );
  return MaterialApp.router(
    routerConfig: router,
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

Finder _filled(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );

void main() {
  testWidgets('not found hides the raw router error and offers one way back',
      (tester) async {
    _size(tester, 390, 900);
    await tester.pumpWidget(
      _host(const ErrorScreen(error: _rawRouterError, notFound: true)),
    );
    await _settle(tester);

    expect(find.text('Page not found'), findsOneWidget);
    expect(find.text('The link may be old, or the page has moved.'),
        findsOneWidget);
    expect(find.textContaining('GoException'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    expect(find.text('Report Issue'), findsNothing);
    expect(_filled('Go Back'), findsOneWidget);
  });

  testWidgets('an error with a reason shows it, retry first', (tester) async {
    _size(tester, 390, 900);
    await tester.pumpWidget(
      _host(const ErrorScreen(error: 'Child profile not found.')),
    );
    await _settle(tester);

    expect(find.text('Oops! Something went wrong'), findsOneWidget);
    expect(find.text('This page didn\'t load. Try again, or go back.'),
        findsOneWidget);
    expect(find.textContaining('We encountered'), findsNothing);
    expect(find.text('Child profile not found.'), findsOneWidget);
    expect(find.text('Error Details:'), findsNothing);
    expect(_filled('Try Again'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Go Back'), findsOneWidget);
    expect(find.text('Report Issue'), findsNothing);
  });

  testWidgets('a generic error does not repeat itself in a card',
      (tester) async {
    _size(tester, 390, 900);
    await tester.pumpWidget(
      _host(const ErrorScreen(error: 'An unexpected error occurred')),
    );
    await _settle(tester);
    expect(find.text('An unexpected error occurred'), findsNothing);
    expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
  });

  testWidgets('Arabic', (tester) async {
    _size(tester, 390, 900);
    await tester.pumpWidget(_host(
      const ErrorScreen(error: _rawRouterError, notFound: true),
      language: 'ar',
    ));
    await _settle(tester);
    expect(find.text('الصفحة غير موجودة'), findsOneWidget);
    expect(find.text('قد يكون الرابط قديمًا، أو أن الصفحة نُقلت.'),
        findsOneWidget);
  });

  for (final notFound in [true, false]) {
    for (final language in ['en', 'ar']) {
      for (final dark in [false, true]) {
        for (final width in [390.0, 1280.0]) {
          final tag = '${notFound ? 'not found' : 'error'}, $language, '
              'dark: $dark, ${width.toInt()} wide';
          testWidgets('system page fits ($tag)', (tester) async {
            _size(tester, width, 900);
            await tester.pumpWidget(_host(
              ErrorScreen(
                error: notFound
                    ? _rawRouterError
                    : 'A rather long reason that wraps onto a second line '
                        'on a phone',
                notFound: notFound,
              ),
              language: language,
              dark: dark,
            ));
            await _settle(tester);
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  }
}
