import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/progress_record.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/progress_controller.dart';
import 'package:kinder_world/core/repositories/progress_repository.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/subject_screen.dart';

/// The child has finished the first math lesson.
class _FakeProgress implements ProgressRepository {
  _FakeProgress({this.done = const ['lesson_math_01']});

  final List<String> done;

  @override
  Future<List<ProgressRecord>> getProgressForChild(String childId) async => [
        for (final (i, id) in done.indexed)
          ProgressRecord(
            id: 'r$i',
            childId: childId,
            activityId: id,
            date: DateTime(2026, 11, 18),
            score: 100,
            duration: 10,
            xpEarned: 50,
            completionStatus: CompletionStatus.completed,
            syncStatus: 'synced',
            createdAt: DateTime(2026, 11, 18),
            updatedAt: DateTime(2026, 11, 18),
          ),
      ];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  bool dark = false,
  Locale locale = const Locale('en'),
  String subject = 'math',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentChildIdProvider.overrideWithValue('child-1'),
        progressRepositoryProvider.overrideWithValue(_FakeProgress()),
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
        home: Scaffold(body: SubjectScreen(subject: subject)),
      ),
    ),
  );
  // The mascot greets a few times and then rests.
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

void main() {
  for (final dark in [false, true]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final size in const [Size(390, 1600), Size(1280, 1600)]) {
        testWidgets(
            'subject map: sky frame, banner, no overflow '
            '(${dark ? 'dark' : 'light'}, ${locale.languageCode}, '
            '${size.width.toInt()})', (tester) async {
          await _pump(tester, size, dark: dark, locale: locale);

          expect(tester.takeException(), isNull);
          expect(find.byType(ChildSkyPage), findsOneWidget);
          expect(find.byType(ChildPageHeader), findsOneWidget);
          expect(find.byType(AppBar), findsNothing);
          expect(find.byType(StickerCard), findsWidgets);
        });
      }
    }
  }

  testWidgets('the demo lessons are back as stops on the map', (tester) async {
    await _pump(tester, const Size(390, 1600));

    expect(find.text('Learning map'), findsOneWidget);
    // Every lesson has a stop; the next lesson also has its "continue" card.
    expect(find.text('Counting Numbers 1-10'), findsOneWidget);
    expect(find.text('Addition Basics'), findsNWidgets(2));
    expect(find.text('Shapes and Patterns'), findsOneWidget);
    // Done: a tick. Next: the mascot stands by it. After that: locked.
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    expect(find.byType(KwMascot), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
  });

  testWidgets('a locked stop says which lesson comes first', (tester) async {
    await _pump(tester, const Size(390, 1600));

    await tester.tap(find.byIcon(Icons.lock_rounded));
    await tester.pump();
    expect(find.text('Finish "Addition Basics" first'), findsOneWidget);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('the road starts on the reading side ($language)',
        (tester) async {
      await _pump(tester, const Size(390, 1600), locale: Locale(language));

      final first = tester.getCenter(find.text('Counting Numbers 1-10')).dx;
      final third = tester.getCenter(find.text('Shapes and Patterns')).dx;
      final second = tester
          .getCenter(find.text('Addition Basics').last)
          .dx; // the stop, not the "continue" card above the map
      // Stops one and three sit in the middle; stop two leans towards the
      // end of the reading direction.
      expect((first - third).abs(), lessThan(1));
      if (language == 'ar') {
        expect(second, lessThan(first));
      } else {
        expect(second, greaterThan(first));
      }
    });
  }

  testWidgets('a subject with no path: mascot and a message', (tester) async {
    await _pump(
      tester,
      const Size(390, 844),
      locale: const Locale('ar'),
      subject: 'arabic',
    );

    expect(find.byType(KwMascot), findsOneWidget);
    expect(find.text('لا توجد دروس'), findsOneWidget);
    expect(find.text('0 / 0'), findsOneWidget);
  });
}
