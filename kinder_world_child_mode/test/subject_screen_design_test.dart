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

class _FakeProgress implements ProgressRepository {
  @override
  Future<List<ProgressRecord>> getProgressForChild(String childId) async =>
      const [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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
        home: const SubjectScreen(subject: 'math'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final dark in [false, true]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        testWidgets(
            'subject page: sky frame, banner, no overflow '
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

  testWidgets('no lessons: mascot and a message instead of a blank list',
      (tester) async {
    await _pump(tester, const Size(390, 844), locale: const Locale('ar'));

    expect(find.byType(KwMascot), findsOneWidget);
    expect(find.text('لا توجد دروس'), findsOneWidget);
    expect(find.text('الدروس المتاحة: 0'), findsOneWidget);
    expect(find.text('0 / 0'), findsOneWidget);
    // The page name is the header and the banner title.
    expect(find.text('الرياضيات'), findsNWidgets(2));
  });
}
