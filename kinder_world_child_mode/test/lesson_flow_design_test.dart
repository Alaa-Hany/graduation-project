import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/lesson_content_provider.dart';
import 'package:kinder_world/features/child_mode/learn/lesson_flow_screen.dart';

const _lesson = LearnLessonContent(
  id: 'math_01',
  title: 'Counting Numbers 1-10',
  description: 'Learn to count from 1 to 10',
  content: 'Count each object carefully and say the number out loud.',
  durationMinutes: 15,
  xpReward: 50,
  difficulty: 'beginner',
  category: 'educational',
);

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
      overrides: [
        lessonContentProvider.overrideWith((ref, id) async => _lesson),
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
        home: const LessonFlowScreen(lessonId: 'math_01'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapMain(WidgetTester tester) async {
  final button = find.byType(StickerButton);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  for (final dark in [false, true]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        testWidgets(
            'lesson flow: every step fits on the sky page '
            '(${dark ? 'dark' : 'light'}, ${locale.languageCode}, '
            '${size.width.toInt()})', (tester) async {
          await _pump(tester, size, dark: dark, locale: locale);
          expect(find.byType(ChildSkyPage), findsOneWidget);
          expect(find.byType(AppBar), findsNothing);
          // Intro, content, practice, quiz, result.
          for (var step = 0; step < 4; step++) {
            expect(tester.takeException(), isNull);
            await _tapMain(tester);
          }
          expect(tester.takeException(), isNull);
          expect(find.byType(KwMascot), findsOneWidget);
        });
      }
    }
  }

  testWidgets('intro shows minutes, XP and difficulty in Arabic',
      (tester) async {
    await _pump(tester, const Size(390, 844), locale: const Locale('ar'));

    expect(find.text('15 د'), findsOneWidget);
    expect(find.text('مبتدئ'), findsOneWidget);
    expect(find.text('15 min'), findsNothing);
    expect(find.text('beginner'), findsNothing);
  });

  testWidgets('the bar starts at step one, not full', (tester) async {
    await _pump(tester, const Size(390, 844));

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, moreOrLessEquals(0.2));
    expect(find.text('1 / 5'), findsOneWidget);
  });
}
