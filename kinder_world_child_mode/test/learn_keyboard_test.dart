import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/public_content.dart';
import 'package:kinder_world/core/providers/content_controller.dart';
import 'package:kinder_world/core/repositories/public_content_repository.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/learn_screen.dart';

class _FakeContent extends StateNotifier<ContentState>
    implements ContentController {
  _FakeContent() : super(const ContentState());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(Locale locale, {bool dark = false}) {
  return ProviderScope(
    overrides: [
      contentControllerProvider.overrideWith((ref) => _FakeContent()),
      publicContentCategoriesProvider.overrideWith(
        (ref) async => const <PublicContentCategory>[],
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
      home: const LearnScreen(),
    ),
  );
}

/// Name of the card that has keyboard focus, or null when focus is elsewhere
/// (the search field, for one).
String? _focusedCard() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final pressable = context.findAncestorWidgetOfExactType<KwPressable>();
  return pressable?.semanticLabel;
}

Future<List<String?>> _tabThrough(WidgetTester tester, int count) async {
  final seen = <String?>[];
  for (var i = 0; i < count; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    seen.add(_focusedCard());
  }
  return seen;
}

void main() {
  const english = ['Behavioral', 'Educational', 'Skillful', 'Entertaining'];
  const arabic = ['السلوكي', 'التعليمي', 'المهاري', 'الترفيهي'];

  for (final (locale, names) in const [
    (Locale('en'), english),
    (Locale('ar'), arabic),
  ]) {
    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      testWidgets(
          'Tab visits the search field, then every card in reading order '
          '(${locale.languageCode}, ${size.width.toInt()})', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_host(locale));
        await tester.pumpAndSettle();

        final seen = await _tabThrough(tester, 5);
        expect(seen, [null, ...names]);
      });
    }
  }

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('${key.keyLabel} on a focused card opens it', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(const Locale('en')));
      await tester.pumpAndSettle();

      await _tabThrough(tester, 2);
      expect(_focusedCard(), 'Behavioral');
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();

      expect(find.byType(LearnScreen), findsNothing);
    });
  }

  testWidgets('a focusable card still fills the width it is given',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 300,
            child: StickerCard(
              onTap: () {},
              child: const Text('x'),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(StickerCard)).width, 300);
  });

  for (final dark in [false, true]) {
    testWidgets(
        'focused card shows a ring that stands out '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(const Locale('en'), dark: dark));
      await tester.pumpAndSettle();

      await _tabThrough(tester, 2);
      final ringFinder = find.descendant(
        of: find.byType(KwPressable).first,
        matching: find.byKey(const ValueKey('kw-focus-ring')),
      );
      expect(ringFinder, findsOneWidget);
      // Dark outer line and white inner line.
      final outer = tester.widget<DecoratedBox>(ringFinder);
      final outerBorder = (outer.decoration as BoxDecoration).border as Border;
      expect(outerBorder.top.width, greaterThanOrEqualTo(3));
      expect(outerBorder.top.color, ChildPalette.ink);
      final inner = tester.widget<DecoratedBox>(
        find
            .descendant(of: ringFinder, matching: find.byType(DecoratedBox))
            .last,
      );
      final innerBorder = (inner.decoration as BoxDecoration).border as Border;
      expect(innerBorder.top.color, Colors.white);
      // The ring sits on the card, the same size as the card.
      expect(
        tester.getSize(ringFinder),
        tester.getSize(find.byType(KwPressable).first),
      );

      // Moving focus away removes the ring.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringFinder, findsNothing);
    });
  }
}
