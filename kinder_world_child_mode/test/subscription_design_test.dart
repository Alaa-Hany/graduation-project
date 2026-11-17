import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/providers/plan_provider.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/parent_mode/subscription/subscription_screen.dart';

Widget _host({String language = 'en', bool dark = false, bool free = true}) {
  return ProviderScope(
    overrides: [
      subscriptionSnapshotProvider.overrideWith(
        (ref) async => SubscriptionSnapshot.fromJson({
          'current_plan_id': free ? 'FREE' : 'PREMIUM',
          'lifecycle': {
            'current_plan_id': free ? 'FREE' : 'PREMIUM',
            'status': free ? 'free' : 'active',
            'last_payment_status': free ? 'not_applicable' : 'succeeded',
            'has_paid_access': !free,
          },
        }),
      ),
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
      home: const SubscriptionScreen(),
    ),
  );
}

void main() {
  testWidgets('free plan: no raw status, locked features keep their names',
      (tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(language: 'ar'));
    await tester.pumpAndSettle();

    expect(find.text('free'), findsNothing);
    // Each locked feature shows its name with the premium note and a lock.
    expect(find.byIcon(Icons.lock_outline_rounded), findsNWidgets(2));
    expect(find.textContaining(' & '), findsNothing);
  });

  testWidgets('a paid plan does not repeat a good payment in a banner',
      (tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(free: false));
    await tester.pumpAndSettle();

    // Once on the plan card, not again in a banner above it.
    expect(find.textContaining('Succeeded'), findsOneWidget);
  });

  testWidgets('plans sit side by side on a wide screen', (tester) async {
    tester.view.physicalSize = const Size(1280, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    final buttons = find.byType(FilledButton);
    final first = tester.getRect(buttons.at(buttons.evaluate().length - 2));
    final last = tester.getRect(buttons.last);
    expect(first.top, closeTo(last.top, 1));
    expect(first.left, greaterThanOrEqualTo((1280 - 720) / 2));
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      testWidgets('fits a phone ($language, dark: $dark)', (tester) async {
        tester.view.physicalSize = const Size(390, 2600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_host(language: language, dark: dark));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
