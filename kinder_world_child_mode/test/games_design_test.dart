import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/public_content.dart';
import 'package:kinder_world/core/providers/progress_controller.dart';
import 'package:kinder_world/core/repositories/public_content_repository.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/learn_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _EmptyRepo implements PublicContentRepository {
  @override
  Future<List<PublicContentItem>> fetchItems({
    String? categorySlug,
    String? contentType,
    String? search,
    int? age,
  }) async =>
      const <PublicContentItem>[];

  @override
  Future<List<PublicContentCategory>> fetchCategories() async =>
      const <PublicContentCategory>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(
  Widget screen, {
  String lang = 'ar',
  Brightness brightness = Brightness.light,
}) {
  const palette = ThemePalettes.defaultPalette;
  return ProviderScope(
    overrides: [
      publicContentRepositoryProvider.overrideWithValue(_EmptyRepo()),
      completedActivityIdsProvider.overrideWith((ref) async => <String>{}),
    ],
    child: MaterialApp(
      theme: brightness == Brightness.dark
          ? AppTheme.darkTheme(palette: palette)
          : AppTheme.lightTheme(palette: palette),
      locale: Locale(lang),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: screen,
    ),
  );
}

void _size(WidgetTester tester, [Size size = const Size(390, 1400)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Games run timers; replace the tree so they are disposed before the test
/// ends.
Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

Iterable<String> _allText(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('games page: Arabic intro, two games, no shared photo',
      (tester) async {
    _size(tester);
    await tester.pumpWidget(
      _host(const EntertainmentDetailScreen(categoryTitle: 'Games')),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('لعبة الألغاز'), findsOneWidget);
    expect(find.text('لعبة الذاكرة'), findsOneWidget);
    for (final text in _allText(tester)) {
      expect(text, isNot(contains('Puzzle World')));
      expect(text, isNot(contains('Memory Match')));
    }
    // Each game has its own drawn cover, not the same photo twice.
    expect(
      find.image(const AssetImage('assets/images/ent_games.png')),
      findsNothing,
    );
  });

  testWidgets('games page lists the arcade games and opens them',
      (tester) async {
    _size(tester, const Size(390, 3200));
    await tester.pumpWidget(
      _host(const EntertainmentDetailScreen(categoryTitle: 'Games')),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final name in const [
      'التقاط النجوم',
      'اضرب الحيوان',
      'فرقعة البالونات',
      'جري السلحفاة',
      'الرسم المرح',
      'إطعام السمك',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    // No game falls through to "coming soon".
    await tester.tap(find.text('إطعام السمك'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('هذا المحتوى سيتوفر قريباً.'), findsNothing);
    expect(find.text('أطعم السمكة في الوقت المناسب.'), findsOneWidget);
    await _dispose(tester);
  });
  for (final brightness in Brightness.values) {
    testWidgets('memory game sits on the sky page (${brightness.name})',
        (tester) async {
      _size(tester);
      await tester.pumpWidget(
        _host(const PremiumMemoryMatchGameScreen(), brightness: brightness),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
      expect(find.byType(ChildSkyPage), findsOneWidget);
      expect(find.byType(ChildPageHeader), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      // No near-black page or board inside the app's own theme.
      for (final scaffold
          in tester.widgetList<Scaffold>(find.byType(Scaffold))) {
        expect(scaffold.backgroundColor, isNot(const Color(0xFF050505)));
      }
      // Six cards on level one: two full rows of three.
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
      expect(find.bySemanticsLabel(RegExp(r'^بطاقة 6،')), findsOneWidget);
      for (final text in _allText(tester)) {
        expect(text, isNot(contains('ذهبية')));
      }

      await _dispose(tester);
    });
  }

  testWidgets('memory level picker is in Arabic', (tester) async {
    _size(tester);
    await tester.pumpWidget(_host(const PremiumMemoryMatchGameScreen()));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('اختيار المستوى'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(find.text('مستويات الذاكرة'), findsOneWidget);
    expect(find.text('3 أزواج · 80 ثانية'), findsOneWidget);
    expect(find.text('الحالي'), findsOneWidget);
    // Locked tiles still show their number, and screen readers hear the
    // level name and that it is locked.
    expect(find.text('2'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^المستوى 2 .*مقفل$')),
      findsOneWidget,
    );
    for (final english in ['Current', 'Locked', 'Completed', 'Choose a']) {
      expect(find.textContaining(english), findsNothing);
    }

    await _dispose(tester);
  });

  testWidgets('picture puzzle shows real numbers in its stats', (tester) async {
    _size(tester);
    await tester.pumpWidget(_host(const PuzzleGameScreen()));
    await tester.pump(const Duration(milliseconds: 800));

    expect(tester.takeException(), isNull);
    // Grid, pieces placed and moves were blank ("x", "/", "").
    expect(find.text('3x3'), findsOneWidget);
    expect(find.text('0/9'), findsOneWidget);
    expect(find.text('x'), findsNothing);
    expect(find.text('/'), findsNothing);

    await _dispose(tester);
  });

  testWidgets('puzzle hub cards use dark ink on their colour', (tester) async {
    _size(tester);
    await tester.pumpWidget(_host(const PuzzleHubGameScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final title = tester.widget<Text>(find.text('بازل الصور'));
    expect(title.style?.color, isNot(Colors.white));
    expect(find.byType(StickerCard), findsWidgets);
  });
}
