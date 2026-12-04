import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/cache/app_cache_store.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/child_profile.dart';
import 'package:kinder_world/core/providers/app_services.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/plan_provider.dart';
import 'package:kinder_world/core/repositories/child_repository.dart';
import 'package:kinder_world/core/services/children_cache_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/subscription/plan_info.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/core/widgets/picture_password_row.dart';
import 'package:kinder_world/features/parent_mode/child_management/child_management_screen.dart';

class _FakeStorage implements SecureStorage {
  @override
  Future<String?> getParentId() async => 'p1';
  @override
  Future<String?> getParentEmail() async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepo implements ChildRepository {
  @override
  Future<List<ChildProfile>> getChildProfilesForParent(String parentId) async =>
      const [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCache implements ChildrenCacheService {
  @override
  Future<ChildrenCacheResult> loadChildrenForParent(
    String parentId, {
    String? parentEmail,
    bool forceRefresh = false,
  }) async =>
      const ChildrenCacheResult(
        children: [],
        snapshot: CacheSnapshot(
          hasData: true,
          freshness: CacheFreshness.missing,
          syncState: CacheSyncState.neverSynced,
        ),
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host({Locale locale = const Locale('en'), bool dark = false}) {
  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(_FakeStorage()),
      childrenCacheServiceProvider.overrideWithValue(_FakeCache()),
      planInfoProvider.overrideWith(
        (ref) async => PlanInfo.fromTier(PlanTier.familyPlus),
      ),
      childRepositoryProvider.overrideWithValue(_FakeRepo()),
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
      home: const ChildManagementScreen(),
    ),
  );
}

void main() {
  testWidgets('add-child form needs an age before it can be saved',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    final addButton = find.descendant(
      of: dialog,
      matching: find.widgetWithText(FilledButton, 'Add Child'),
    );
    bool addEnabled() =>
        tester.widget<FilledButton>(addButton).onPressed != null;

    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      'Laila',
    );
    for (final option in picturePasswordOptions.take(3)) {
      await tester.tap(
        find.descendant(of: dialog, matching: find.byIcon(option.icon)),
      );
    }
    await tester.pumpAndSettle();

    // Name and picture password are done, the age is still empty.
    expect(addEnabled(), isFalse);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7').last);
    await tester.pumpAndSettle();

    expect(addEnabled(), isTrue);
  });

  testWidgets('picked pictures show their place in the password',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(locale: const Locale('ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    // Pick the 3rd picture first, then the 1st.
    for (final index in [2, 0]) {
      await tester.tap(find.descendant(
        of: dialog,
        matching: find.byIcon(picturePasswordOptions[index].icon),
      ));
      await tester.pump();
    }

    expect(find.bySemanticsLabel('صورة 3، رقم 1 من 3'), findsOneWidget);
    expect(find.bySemanticsLabel('صورة 1، رقم 2 من 3'), findsOneWidget);
    expect(find.bySemanticsLabel('صورة 2'), findsOneWidget);
    expect(
        find.descendant(of: dialog, matching: find.text('1')), findsOneWidget);
    expect(
        find.descendant(of: dialog, matching: find.text('2')), findsOneWidget);
    // The default avatar is marked as picked.
    expect(
        find.descendant(of: dialog, matching: find.byIcon(Icons.check_rounded)),
        findsOneWidget);
  });

  for (final dark in [false, true]) {
    for (final lang in ['en', 'ar']) {
      testWidgets(
          'add-child form fits a phone (${dark ? 'dark' : 'light'}, $lang)',
          (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_host(locale: Locale(lang), dark: dark));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        for (final option in picturePasswordOptions.take(3)) {
          await tester.tap(find.byIcon(option.icon));
        }
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AlertDialog), findsOneWidget);
      });
    }
  }
}
