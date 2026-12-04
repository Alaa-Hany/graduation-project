import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/public_content.dart';
import 'package:kinder_world/core/providers/progress_controller.dart';
import 'package:kinder_world/core/repositories/public_content_repository.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/data/learn_catalog.dart';
import 'package:kinder_world/features/child_mode/learn/learn_screen.dart';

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
  String lang = 'en',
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

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('lesson quiz is in Arabic when the app is in Arabic',
      (tester) async {
    _size(tester, const Size(390, 844));
    await tester.pumpWidget(
      _host(const LessonQuizScreen(lessonTitle: 'الشمس'), lang: 'ar'),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('ما لون السماء؟'), findsOneWidget);
    for (final option in ['أزرق', 'أخضر', 'أحمر', 'أصفر']) {
      expect(find.text(option), findsOneWidget);
    }
    expect(find.text('What color is the sky?'), findsNothing);
    expect(find.text('Blue'), findsNothing);
  });

  testWidgets('lesson quiz keeps English text in English', (tester) async {
    _size(tester, const Size(390, 844));
    await tester.pumpWidget(
      _host(const LessonQuizScreen(lessonTitle: 'Sun')),
    );
    await tester.pumpAndSettle();

    expect(find.text('What color is the sky?'), findsOneWidget);
    expect(find.text('Blue'), findsOneWidget);
    expect(find.text('ما لون السماء؟'), findsNothing);
  });

  test('Arabic quiz options line up with the correct answer index', () {
    for (final q in lessonQuizQuestions) {
      final en = q['options'] as List;
      final ar = q['options_ar'] as List;
      expect(ar.length, en.length);
      expect(q['correct'], lessThan(ar.length));
      expect(q['question_ar'], isA<String>());
    }
  });

  for (final width in [390.0, 1280.0]) {
    testWidgets('quiz answers keep a fixed height at width $width',
        (tester) async {
      _size(tester, Size(width, 900));
      await tester.pumpWidget(
        _host(const LessonQuizScreen(lessonTitle: 'Sun')),
      );
      await tester.pumpAndSettle();

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);
      expect(delegate.mainAxisExtent, 104);

      // Rows are 104 + 14 apart on every width: the grid never stretches
      // the cards into tall slabs on a wide screen.
      final blue = tester.getCenter(find.text('Blue'));
      final red = tester.getCenter(find.text('Red'));
      expect(red.dy - blue.dy, moreOrLessEquals(118, epsilon: 0.5));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('quiz answers grow with a large system text size',
      (tester) async {
    _size(tester, const Size(390, 900));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 900),
          textScaler: TextScaler.linear(2),
        ),
        child: _host(const LessonQuizScreen(lessonTitle: 'Sun')),
      ),
    );
    await tester.pumpAndSettle();

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.mainAxisExtent, 208);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quiz question stays readable in dark mode', (tester) async {
    _size(tester, const Size(390, 844));
    await tester.pumpWidget(
      _host(
        const LessonQuizScreen(lessonTitle: 'Sun'),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    final text = tester.widget<Text>(find.text('What color is the sky?'));
    expect(text.style?.color, ChildPalette.text(Brightness.dark));
    expect(tester.takeException(), isNull);
  });

  final emptyPages = <String, Widget>{
    'subject': const EducationalSubjectScreen(subjectTitle: 'Science'),
    'skill': const SkillDetailScreen(skillTitle: 'Drawing'),
  };
  for (final entry in emptyPages.entries) {
    for (final brightness in Brightness.values) {
      testWidgets(
          '${entry.key} with no content shows the mascot '
          '(${brightness.name})', (tester) async {
        _size(tester, const Size(390, 844));
        await tester.pumpWidget(_host(entry.value, brightness: brightness));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(KwMascot), findsOneWidget);
      });
    }
  }
}
