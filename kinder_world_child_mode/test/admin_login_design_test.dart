import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/auth/admin_login_screen.dart';

class _Auth extends StateNotifier<AdminAuthState> implements AdminAuthNotifier {
  _Auth({bool canBootstrap = false, String? error})
      : super(AdminAuthState(
          status: AdminAuthStatus.unauthenticated,
          canBootstrap: canBootstrap,
          errorMessage: error,
        ));

  final logins = <(String, String)>[];

  @override
  Future<bool> login({
    required String email,
    required String password,
    String? twoFactorCode,
  }) async {
    logins.add((email, password));
    return false;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(_Auth auth, {String language = 'en', bool dark = false}) {
  return ProviderScope(
    overrides: [adminAuthProvider.overrideWith((ref) => auth)],
    child: MaterialApp(
      theme: dark
          ? AppTheme.darkTheme(palette: ThemePalettes.defaultPalette)
          : AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
      locale: Locale(language),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: const AdminLoginScreen(),
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void _size(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder _signInButton() => find.ancestor(
      of: find.text('Sign In'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );

void main() {
  testWidgets('door badge, one heading, no first-admin note by default',
      (tester) async {
    _size(tester, 390, 900);
    await tester.pumpWidget(_host(_Auth()));
    await _settle(tester);

    expect(find.text('Admin Portal'), findsOneWidget);
    // The heading and the button.
    expect(find.text('Sign In'), findsNWidgets(2));
    expect(find.text('No admin account yet'), findsNothing);
    expect(find.text('Create the first admin'), findsNothing);
    expect(find.byType(AutofillGroup), findsOneWidget);
  });

  testWidgets('first-admin note explains itself and opens the dialog',
      (tester) async {
    _size(tester, 390, 1000);
    await tester.pumpWidget(_host(_Auth(canBootstrap: true)));
    await _settle(tester);

    expect(find.text('No admin account yet'), findsOneWidget);
    await tester.tap(find.text('Create the first admin'));
    await _settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Create the first admin'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('sign in checks fields, then sends a trimmed email',
      (tester) async {
    _size(tester, 390, 900);
    final auth = _Auth();
    await tester.pumpWidget(_host(auth));
    await _settle(tester);

    await tester.tap(_signInButton());
    await _settle(tester);
    expect(auth.logins, isEmpty);

    await tester.enterText(
        find.byType(TextFormField).first, '  admin@kinderworld.app ');
    await tester.enterText(find.byType(TextFormField).last, 'secret123');
    await tester.tap(_signInButton());
    await _settle(tester);
    expect(auth.logins.single, ('admin@kinderworld.app', 'secret123'));
  });

  testWidgets('a failed sign in reads as a sentence', (tester) async {
    _size(tester, 390, 900);
    await tester.pumpWidget(_host(_Auth(error: 'Invalid credentials')));
    await _settle(tester);
    expect(find.text('Invalid credentials'), findsNothing);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('Arabic', (tester) async {
    _size(tester, 390, 1000);
    await tester.pumpWidget(_host(_Auth(canBootstrap: true), language: 'ar'));
    await _settle(tester);
    expect(find.text('بوابة الإدارة'), findsOneWidget);
    expect(find.text('إنشاء أول مسؤول'), findsOneWidget);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('login fits ($tag)', (tester) async {
          _size(tester, width, 1100);
          await tester.pumpWidget(_host(
            _Auth(canBootstrap: true, error: 'Invalid credentials'),
            language: language,
            dark: dark,
          ));
          await _settle(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
