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
import 'package:kinder_world/core/widgets/child_header.dart';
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

Widget _host(Widget screen) {
  return ProviderScope(
    overrides: [
      publicContentRepositoryProvider.overrideWithValue(_EmptyRepo()),
      completedActivityIdsProvider.overrideWith((ref) async => <String>{}),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => screen),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  final pages = <String, Widget>{
    'Science': const EducationalSubjectScreen(subjectTitle: 'Science'),
    'Drawing': const SkillDetailScreen(skillTitle: 'Drawing'),
    'Honesty': const MethodContentScreen(valueTitle: 'Honesty'),
    'The Sun': const LessonDetailScreen(lessonTitle: 'The Sun'),
    'Quiz: Planets': const LessonQuizScreen(lessonTitle: 'Planets'),
    'Draw a cat': const SkillVideoScreen(videoTitle: 'Draw a cat'),
    'Games': const EntertainmentDetailScreen(categoryTitle: 'Games'),
    'Numbers': const CmsCategoryContentScreen(
      categorySlug: 'numbers',
      axisKey: 'educational',
      title: 'Numbers',
    ),
  };

  for (final entry in pages.entries) {
    testWidgets('${entry.key}: one back button and the page name, no greeting',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(entry.value));
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ChildHeader), findsNothing);
      expect(find.byType(AppBar), findsNothing);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.text(entry.key), findsWidgets);

      // Pages with a search box keep exactly one, and typing in it works.
      final search = find.byType(TextField);
      if (search.evaluate().isNotEmpty) {
        expect(search, findsOneWidget);
        await tester.enterText(search, 'zzz');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('zzz'), findsOneWidget);
      }

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });
  }
}
