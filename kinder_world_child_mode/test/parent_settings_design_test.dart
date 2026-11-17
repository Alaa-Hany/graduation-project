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
import 'package:kinder_world/features/parent_mode/settings/parent_settings_screen.dart';

class _FakeAuth extends StateNotifier<AuthState> implements AuthController {
  _FakeAuth()
      : super(AuthState(
          isAuthenticated: true,
          user: User(
            id: 'p1',
            name: 'Hana',
            email: 'parent@example.com',
            role: 'parent',
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
            isActive: true,
          ),
        ));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host({String language = 'en', bool dark = false}) {
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith((ref) => _FakeAuth()),
      planInfoProvider.overrideWith(
        (ref) async => PlanInfo.fromTier(PlanTier.familyPlus),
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
      home: const ParentSettingsScreen(),
    ),
  );
}

void main() {
  testWidgets('edit profile is a named button', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(find.byTooltip('Edit Profile'), findsOneWidget);
  });

  testWidgets('Arabic section labels are not letter-spaced', (tester) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(language: 'ar'));
    await tester.pumpAndSettle();

    final label = tester.widget<Text>(find.text('الحساب'));
    expect(label.style?.letterSpacing, 0);
  });

  testWidgets('the list keeps to a 720 column on a wide screen',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    final tile = tester.getRect(find.text('Hana'));
    expect(tile.left, greaterThanOrEqualTo((1280 - 720) / 2));
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      testWidgets('fits a phone ($language, dark: $dark)', (tester) async {
        tester.view.physicalSize = const Size(390, 2000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_host(language: language, dark: dark));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
