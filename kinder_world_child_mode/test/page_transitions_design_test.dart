import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/theme/app_page_transitions.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';

final _navigator = GlobalKey<NavigatorState>();

Widget _host({
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
}) {
  return MaterialApp(
    navigatorKey: _navigator,
    theme: AppTheme.lightTheme(palette: ThemePalettes.defaultPalette)
        .copyWith(platform: TargetPlatform.android),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: Directionality(textDirection: direction, child: child!),
    ),
    home: const Scaffold(body: Text('First')),
  );
}

void _push() {
  _navigator.currentState!.push(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Second')),
    ),
  );
}

double _incomingDx(WidgetTester tester) {
  final slides = tester.widgetList<SlideTransition>(
    find.ancestor(
      of: find.text('Second'),
      matching: find.byType(SlideTransition),
    ),
  );
  // The closest one moves the incoming page.
  return slides.first.position.value.dx;
}

void main() {
  test('one transition on every platform except Apple', () {
    for (final theme in [
      AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
      AppTheme.darkTheme(palette: ThemePalettes.defaultPalette),
      AppTheme.highContrastLightTheme(palette: ThemePalettes.defaultPalette),
      AppTheme.highContrastDarkTheme(palette: ThemePalettes.defaultPalette),
    ]) {
      final builders = theme.pageTransitionsTheme.builders;
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        expect(builders[platform], isA<KwPageTransitionsBuilder>());
      }
      expect(builders[TargetPlatform.iOS],
          isA<CupertinoPageTransitionsBuilder>());
    }
  });

  testWidgets('the new page comes in from the right in English',
      (tester) async {
    await tester.pumpWidget(_host());
    _push();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(_incomingDx(tester), greaterThan(0));
    await tester.pumpAndSettle();
    expect(_incomingDx(tester), 0);
  });

  testWidgets('and from the left in Arabic', (tester) async {
    await tester.pumpWidget(_host(direction: TextDirection.rtl));
    _push();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(_incomingDx(tester), lessThan(0));
  });

  testWidgets('it takes the medium motion token', (tester) async {
    await tester.pumpWidget(_host());
    _push();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_incomingDx(tester), 0);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('reduce motion: the page is simply there', (tester) async {
    await tester.pumpWidget(_host(reduceMotion: true));
    _push();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      find.ancestor(
        of: find.text('Second'),
        matching: find.byType(SlideTransition),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.text('Second'),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
  });
}
