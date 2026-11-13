import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/widgets/picture_password_row.dart';

Widget _host(List<String> password, {Key? revealKey}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: Scaffold(
      body: Center(
        child: PicturePasswordReveal(key: revealKey, picturePassword: password),
      ),
    ),
  );
}

void main() {
  testWidgets('picture password stays hidden until the parent asks',
      (tester) async {
    await tester.pumpWidget(_host(const ['apple', 'ball', 'cat']));
    await tester.pumpAndSettle();

    expect(find.byType(PicturePasswordRow), findsNothing);
    expect(find.text('Show picture password'), findsOneWidget);

    await tester.tap(find.text('Show picture password'));
    await tester.pumpAndSettle();

    expect(find.byType(PicturePasswordRow), findsOneWidget);
    expect(find.text('Hide'), findsOneWidget);

    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();

    expect(find.byType(PicturePasswordRow), findsNothing);
  });

  testWidgets('a different child starts hidden again', (tester) async {
    await tester.pumpWidget(
      _host(const ['apple', 'ball', 'cat'], revealKey: const ValueKey('1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show picture password'));
    await tester.pumpAndSettle();
    expect(find.byType(PicturePasswordRow), findsOneWidget);

    // Same slot in the tree, another child: keyed the way the screens do it.
    await tester.pumpWidget(
      _host(const ['dog', 'fish', 'lion'], revealKey: const ValueKey('2')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PicturePasswordRow), findsNothing);
    expect(find.text('Show picture password'), findsOneWidget);
  });

  testWidgets('renders nothing when the password is not known',
      (tester) async {
    await tester.pumpWidget(_host(const []));
    await tester.pumpAndSettle();

    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(PicturePasswordRow), findsNothing);
  });
}
