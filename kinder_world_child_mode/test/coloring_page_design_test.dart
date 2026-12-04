import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/coloring_page_screen.dart';

const _svg = 'assets/images/coloring/house_coloring_fixed.svg';

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  bool dark = false,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [currentChildProvider.overrideWithValue(null)],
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
        home: const ColoringPageScreen(svgAssetPath: _svg, title: 'House'),
      ),
    ),
  );
  // The SVG comes from the asset bundle, which needs real async time.
  await tester.runAsync(() => Future<void>.delayed(
        const Duration(milliseconds: 300),
      ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Finder _bubbles() => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.selected != null,
    );

Finder _control(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(StickerCard),
    );

void main() {
  for (final dark in [false, true]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        testWidgets(
            'coloring page sits on the sky page with every colour in view '
            '(${dark ? 'dark' : 'light'}, ${locale.languageCode}, '
            '${size.width.toInt()})', (tester) async {
          await _pump(tester, size, dark: dark, locale: locale);

          expect(tester.takeException(), isNull);
          expect(find.byType(ChildSkyPage), findsOneWidget);
          expect(find.byType(ChildPageHeader), findsOneWidget);
          expect(find.byType(AppBar), findsNothing);

          // All 17 colours are on screen; nothing hides behind a scroll.
          expect(_bubbles(), findsNWidgets(17));
          final screen = Offset.zero & size;
          for (final element in _bubbles().evaluate()) {
            final box = element.renderObject! as RenderBox;
            final rect = box.localToGlobal(Offset.zero) & box.size;
            expect(screen.contains(rect.topLeft), isTrue);
            expect(screen.contains(rect.bottomRight), isTrue);
          }
        });
      }
    }
  }

  testWidgets('the header shows the display name, not the saved title',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [currentChildProvider.overrideWithValue(null)],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [Locale('en'), Locale('ar')],
          locale: Locale('ar'),
          home: ColoringPageScreen(
            svgAssetPath: _svg,
            title: 'Coloring Page 2',
            displayTitle: 'صفحة تلوين 2',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('صفحة تلوين 2'), findsOneWidget);
    expect(find.text('Coloring Page 2'), findsNothing);
  });

  testWidgets('the chosen colour shows a tick that moves with the choice',
      (tester) async {
    await _pump(tester, const Size(390, 844));

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    final first = tester.getCenter(find.byIcon(Icons.check_rounded));

    await tester.tap(_bubbles().at(4));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(tester.getCenter(find.byIcon(Icons.check_rounded)), isNot(first));
  });

  testWidgets('undo and redo start disabled; the eraser lights up when picked',
      (tester) async {
    await _pump(tester, const Size(390, 844), locale: const Locale('ar'));

    expect(find.text('تراجع'), findsOneWidget);
    expect(tester.widget<StickerCard>(_control('تراجع')).onTap, isNull);
    expect(tester.widget<StickerCard>(_control('إعادة')).onTap, isNull);

    final eraser = _control('ممحاة');
    final before = tester.widget<StickerCard>(eraser).color;
    await tester.tap(eraser);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<StickerCard>(eraser).color, isNot(before));
  });
}
