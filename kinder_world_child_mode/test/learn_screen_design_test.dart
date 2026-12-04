import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/public_content.dart';
import 'package:kinder_world/core/providers/content_controller.dart';
import 'package:kinder_world/core/repositories/public_content_repository.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/child_header.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/learn_screen.dart';

class _FakeContent extends StateNotifier<ContentState>
    implements ContentController {
  _FakeContent() : super(const ContentState());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host() {
  return ProviderScope(
    overrides: [
      contentControllerProvider.overrideWith((ref) => _FakeContent()),
      publicContentCategoriesProvider.overrideWith(
        (ref) async => const [
          PublicContentCategory(
            id: 1,
            axisKey: 'educational',
            slug: 'numbers',
            titleEn: 'Numbers',
            titleAr: 'أرقام',
            contentCount: 7,
          ),
        ],
      ),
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
      home: const LearnScreen(),
    ),
  );
}

void main() {
  testWidgets('learn page has its own title and no repeated greeting',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(find.text('Learn'), findsOneWidget);
    expect(find.byType(ChildHeader), findsNothing);
    for (final title in ['Behavioral', 'Educational', 'Skillful', 'Entertaining']) {
      expect(find.text(title), findsOneWidget);
    }
    // The count on the card comes from the published categories.
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('category cards stay card-sized on a wide screen',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    final cards = find.byType(KwPressable);
    expect(cards, findsNWidgets(4));
    final first = tester.getSize(cards.first);
    expect(first.width, lessThanOrEqualTo(180));
    // All four share one row.
    final tops = [
      for (var i = 0; i < 4; i++) tester.getTopLeft(cards.at(i)).dy,
    ];
    expect(tops.toSet().length, 1);
  });
}
