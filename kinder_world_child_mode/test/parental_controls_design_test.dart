import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/providers/app_services.dart';
import 'package:kinder_world/core/providers/plan_provider.dart';
import 'package:kinder_world/core/subscription/plan_info.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/premium_section_upsell.dart';
import 'package:kinder_world/features/parent_mode/controls/parental_controls_screen.dart';

class _FakeNetwork implements NetworkService {
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async =>
      Response<T>(
        data: {
          'settings': {
            'sleep_mode': true,
            'bedtime': '20:00',
            'wake_time': '07:00',
          },
        } as T,
        requestOptions: RequestOptions(path: path),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host({
  String language = 'en',
  bool dark = false,
  PlanTier tier = PlanTier.familyPlus,
}) {
  return ProviderScope(
    overrides: [
      networkServiceProvider.overrideWithValue(_FakeNetwork()),
      planInfoStateProvider.overrideWithValue(
        AsyncValue.data(PlanInfo.fromTier(tier)),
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
      home: const ParentalControlsScreen(),
    ),
  );
}

void main() {
  testWidgets('switch knob differs from its track when on', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Switch));
    final colors = Theme.of(context).colorScheme;
    final toggle = tester.widget<Switch>(find.byType(Switch));
    expect(toggle.value, isTrue);
    expect(toggle.activeTrackColor, colors.primary);
    expect(
      toggle.thumbColor!.resolve({WidgetState.selected}),
      isNot(colors.primary),
    );
  });

  testWidgets('times read left to right in Arabic', (tester) async {
    await tester.pumpWidget(_host(language: 'ar'));
    await tester.pumpAndSettle();

    final bedtime = tester.widget<Text>(find.text('20:00'));
    expect(bedtime.textDirection, TextDirection.ltr);
    expect(find.text('07:00'), findsOneWidget);
  });

  testWidgets('a locked plan dims the controls, not the upgrade box',
      (tester) async {
    await tester.pumpWidget(_host(tier: PlanTier.free));
    await tester.pumpAndSettle();

    final upsell = find.byType(PremiumSectionUpsell);
    expect(upsell, findsOneWidget);
    expect(
      find.ancestor(of: upsell, matching: find.byType(Opacity)),
      findsNothing,
    );
    final dimmed = tester.widget<Opacity>(
      find.ancestor(of: find.byType(Switch), matching: find.byType(Opacity)),
    );
    expect(dimmed.opacity, lessThan(1));
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      testWidgets('fits a phone ($language, dark: $dark)', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _host(language: language, dark: dark, tier: PlanTier.free),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
