import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/faq_item.dart';
import 'package:kinder_world/core/models/privacy_settings.dart';
import 'package:kinder_world/core/models/support_ticket_record.dart';
import 'package:kinder_world/core/models/user.dart';
import 'package:kinder_world/core/providers/auth_controller.dart';
import 'package:kinder_world/core/providers/change_password_controller.dart';
import 'package:kinder_world/core/providers/privacy_provider.dart';
import 'package:kinder_world/core/providers/profile_controller.dart';
import 'package:kinder_world/core/providers/support_controller.dart';
import 'package:kinder_world/core/services/content_service.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/about_screen.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/accessibility_settings_screen.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/change_password_screen.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/contact_us_screen.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/help_screen.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/privacy_settings_screen.dart';
import 'package:kinder_world/features/parent_mode/settings/screens/profile_screen.dart';

import 'test_shared_preferences.dart';

class _FakeContent implements ContentService {
  @override
  Future<String> getAbout() async => '';

  @override
  Future<List<FaqItem>> getFaq() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfile extends StateNotifier<AsyncValue<void>>
    implements ProfileController {
  _FakeProfile() : super(const AsyncValue.data(null));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePassword extends StateNotifier<AsyncValue<void>>
    implements ChangePasswordController {
  _FakePassword() : super(const AsyncValue.data(null));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSupport extends StateNotifier<SupportState>
    implements SupportController {
  _FakeSupport()
      : super(const SupportState(tickets: [
          SupportTicketRecord(
            id: 1,
            subject: 'Billing question',
            message: 'x',
            category: 'billing_issue',
            status: 'in_progress',
            replyCount: 1,
          ),
        ]));

  @override
  Future<void> loadTickets() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<Widget> _host(Widget page,
    {String language = 'en', bool dark = false}) async {
  final prefs = await createSharedPreferencesOverrides();
  return ProviderScope(
    overrides: [
      ...prefs,
      contentServiceProvider.overrideWithValue(_FakeContent()),
      privacyProvider.overrideWith(
        (ref) async => const PrivacySettings(
          analyticsEnabled: true,
          personalizedRecommendations: true,
          dataCollectionOptOut: false,
        ),
      ),
      meProvider.overrideWith(
        (ref) async => User(
          id: 'p1',
          name: 'Hana',
          email: 'parent@example.com',
          role: 'parent',
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
          isActive: true,
        ),
      ),
      supportControllerProvider.overrideWith((ref) => _FakeSupport()),
      profileControllerProvider.overrideWith((ref) => _FakeProfile()),
      changePasswordControllerProvider.overrideWith((ref) => _FakePassword()),
    ],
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
      home: page,
    ),
  );
}

final _pages = <String, Widget>{
  'about': const ParentAboutScreen(),
  'help': const ParentHelpScreen(),
  'privacy': const ParentPrivacySettingsScreen(),
  'profile': const ParentProfileScreen(),
  'change password': const ParentChangePasswordScreen(),
  'contact us': const ParentContactUsScreen(),
  'accessibility': const AccessibilitySettingsScreen(),
};

void main() {
  testWidgets('accessibility preview speaks the app language', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      await _host(const AccessibilitySettingsScreen(), language: 'ar'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Preview'), findsNothing);
    expect(find.text('Start Learning'), findsNothing);
    expect(find.text('معاينة'), findsOneWidget);
    expect(find.text('ابدأ التعلّم'), findsOneWidget);
  });

  testWidgets('a ticket shows its status once, in the chip', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(await _host(const ParentContactUsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Billing question'), findsOneWidget);
    expect(find.textContaining('•'), findsNothing);
  });

  testWidgets('about lists the legal pages as rows', (tester) async {
    await tester.pumpWidget(await _host(const ParentAboutScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byIcon(Icons.description_outlined), findsOneWidget);
  });

  for (final page in _pages.entries) {
    for (final language in ['en', 'ar']) {
      for (final dark in [false, true]) {
        testWidgets('${page.key} fits a phone ($language, dark: $dark)',
            (tester) async {
          tester.view.physicalSize = const Size(390, 1600);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            await _host(page.value, language: language, dark: dark),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('${page.key} keeps to a 720 column on a wide screen',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(await _host(page.value));
      await tester.pumpAndSettle();

      final scrollables = find.byType(Scrollable);
      expect(scrollables, findsWidgets);
      // Nothing inside the page body sits closer than the reading column's
      // edge (the app bar spans the window and is left out).
      final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
      final texts = find.byType(Text).evaluate().where((e) {
        final box = e.renderObject as RenderBox?;
        if (box == null || !box.hasSize || !box.attached) return false;
        return box.localToGlobal(Offset.zero).dy > appBarBottom;
      });
      for (final element in texts) {
        final box = element.renderObject as RenderBox;
        final left = box.localToGlobal(Offset.zero).dx;
        expect(left, greaterThanOrEqualTo((1280 - 720) / 2 - 1));
      }
    });
  }
}
