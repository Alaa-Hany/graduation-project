import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/child_design_system.dart';

Widget _host(String language, int streak) {
  return MaterialApp(
    theme: AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
    locale: Locale(language),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: Scaffold(body: Center(child: ChildStreakBadge(streak: streak))),
  );
}

void main() {
  testWidgets('streak badge is translated', (tester) async {
    await tester.pumpWidget(_host('en', 1));
    await tester.pumpAndSettle();
    expect(find.text('1 day'), findsOneWidget);

    await tester.pumpWidget(_host('en', 5));
    await tester.pumpAndSettle();
    expect(find.text('5 days'), findsOneWidget);

    await tester.pumpWidget(_host('ar', 5));
    await tester.pumpAndSettle();
    expect(find.text('5 أيام'), findsOneWidget);
    expect(find.textContaining('day'), findsNothing);

    await tester.pumpWidget(_host('ar', 12));
    await tester.pumpAndSettle();
    expect(find.text('12 يومًا'), findsOneWidget);
  });

  testWidgets('no badge without a streak', (tester) async {
    await tester.pumpWidget(_host('en', 0));
    await tester.pumpAndSettle();
    expect(find.byType(Text), findsNothing);
  });
}
