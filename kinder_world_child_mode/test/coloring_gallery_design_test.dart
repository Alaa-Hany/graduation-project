import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/public_content.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/repositories/public_content_repository.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/child_header.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/coloring_gallery_screen.dart';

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
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host({required bool dark}) {
  return ProviderScope(
    overrides: [
      publicContentRepositoryProvider.overrideWithValue(_EmptyRepo()),
      currentChildProvider.overrideWithValue(null),
    ],
    child: MaterialApp(
      theme: dark
          ? AppTheme.darkTheme(palette: ThemePalettes.defaultPalette)
          : AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: const ColoringGalleryScreen(),
    ),
  );
}

void main() {
  for (final dark in [false, true]) {
    testWidgets(
        'coloring gallery uses the shared header and sky background '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(dark: dark));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.byType(ChildPageHeader), findsOneWidget);
      expect(find.text('Coloring'), findsOneWidget);
      expect(find.byType(ChildSkyBackground), findsOneWidget);
      expect(find.byType(ChildHeader), findsNothing);
      expect(find.byType(AppBar), findsNothing);
      // Both tabs are still there.
      expect(find.byType(Tab), findsNWidgets(2));
    });
  }
}
