import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/cache/app_cache_store.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/ai_buddy_models.dart';
import 'package:kinder_world/core/models/child_profile.dart';
import 'package:kinder_world/core/providers/ai_buddy_provider.dart';
import 'package:kinder_world/core/providers/app_services.dart';
import 'package:kinder_world/core/providers/plan_provider.dart';
import 'package:kinder_world/core/services/ai_buddy_service.dart';
import 'package:kinder_world/core/services/children_cache_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/subscription/plan_info.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/parent_mode/reports/report_models.dart';
import 'package:kinder_world/features/parent_mode/reports/report_service.dart';
import 'package:kinder_world/features/parent_mode/reports/reports_screen.dart';

final _child = ChildProfile(
  id: '27',
  name: 'Omar',
  age: 9,
  avatar: 'assets/images/avatars/boy1.png',
  avatarPath: 'assets/images/avatars/boy1.png',
  interests: const [],
  level: 3,
  xp: 2450,
  streak: 5,
  favorites: const [],
  parentId: 'p1',
  picturePassword: const ['fish', 'lion', 'house'],
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 2),
  totalTimeSpent: 120,
  activitiesCompleted: 14,
);

class _FakeStorage implements SecureStorage {
  @override
  bool get hasCachedUserEmail => false;
  @override
  Future<String?> getParentId() async => 'p1';
  @override
  Future<String?> getParentEmail() async => null;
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
      ChildrenCacheResult(
        children: [_child],
        snapshot: const CacheSnapshot(
          hasData: true,
          freshness: CacheFreshness.freshServerBacked,
          syncState: CacheSyncState.synced,
        ),
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeReports implements ParentReportService {
  @override
  Future<ChildReportLoadResult> loadChildReport({
    required ChildProfile child,
    required ReportPeriod period,
    bool forceRefresh = false,
    bool includeAdvancedReports = true,
  }) async {
    final start =
        DateTime(2026, 11, 13).subtract(Duration(days: period.days - 1));
    return ChildReportLoadResult(
      source: ChildReportSource.liveServer,
      report: ChildReportData(
        child: child,
        period: period,
        filteredRecords: const [],
        dailyPoints: [
          for (var i = 0; i < period.days; i++)
            ReportDailyPoint(
              date: start.add(Duration(days: i)),
              activitiesCompleted: i.isEven ? 2 : 0,
              lessonsCompleted: 0,
              screenTimeMinutes: 0,
            ),
        ],
        totalActivitiesCompleted: 8,
        totalSessions: 8,
        totalLessonsCompleted: 0,
        totalScreenTimeMinutes: 20,
        averageScore: 90,
        completionRate: 0.8,
        topContentType: null,
        moodCounts: const {},
        currentMood: null,
        achievements: const [],
        recentSessions: [
          ReportRecentSession(
            title: 'Fun Numbers Quiz',
            contentType: 'other',
            score: 100,
            durationMinutes: 3,
            completedAt: DateTime(2026, 11, 13),
            completionStatus: 'completed',
          ),
        ],
        usesRecordedSessions: true,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBuddy implements AiBuddyService {
  @override
  Future<AiBuddyVisibilitySummary> getChildVisibilitySummary({
    required int childId,
  }) async =>
      AiBuddyVisibilitySummary.fromJson({
        'child_id': childId,
        'child_name': 'Omar',
        'parent_summary': 'Recent focus areas: general_help.',
        'provider': {'configured': true, 'mode': 'x', 'status': 'ready'},
        'usage_metrics': {'sessions_count': 1, 'messages_count': 6},
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host({String language = 'en'}) {
  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(_FakeStorage()),
      childrenCacheServiceProvider.overrideWithValue(_FakeCache()),
      planInfoProvider.overrideWith(
        (ref) async => PlanInfo.fromTier(PlanTier.free),
      ),
      parentReportServiceProvider.overrideWithValue(_FakeReports()),
      aiBuddyServiceProvider.overrideWithValue(_FakeBuddy()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme(palette: ThemePalettes.defaultPalette),
      locale: Locale(language),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: const ReportsScreen(),
    ),
  );
}

void main() {
  testWidgets('reports show readable values instead of raw ones',
      (tester) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    // Unknown content type is dropped from the line, not "Not available".
    expect(find.textContaining('Not available'), findsNothing);
    expect(find.text('3 min'), findsOneWidget);
    // The score has its own chip at the end of the row.
    expect(find.text('100%'), findsOneWidget);

    // Internal topic ids in the server summary read as words.
    expect(find.textContaining('general_help'), findsNothing);
    expect(find.textContaining('general help'), findsOneWidget);

    // AI Buddy counters are named for what they count.
    expect(find.text('Chats: 1'), findsOneWidget);
    expect(find.text('Messages: 6'), findsOneWidget);
  });

  testWidgets('trend chart names its dates and sums the year by month',
      (tester) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(find.text('Daily Trend'), findsOneWidget);
    expect(find.text('Nov 7 – Nov 13'), findsOneWidget);
    // Seven day bars, each with its weekday.
    expect(find.text('Fri\n13'), findsOneWidget);

    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();

    expect(find.text('Monthly Trend'), findsOneWidget);
    expect(find.text('Daily Trend'), findsNothing);
    expect(find.text('Jun'), findsOneWidget);
    // The range starts and ends in November: the first one carries its year.
    expect(find.text('Nov\n2025'), findsOneWidget);
    expect(find.text('Nov'), findsOneWidget);
    expect(find.text('Jan\n2026'), findsOneWidget);
  });

  testWidgets('Arabic chart dates use the same digits as the bar numbers',
      (tester) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(language: 'ar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('7 نوفمبر'), findsOneWidget);
    expect(find.textContaining(RegExp('[٠-٩]')), findsNothing);
  });

  testWidgets('screen time and progress read in the app language',
      (tester) async {
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(language: 'ar'));
    await tester.pumpAndSettle();

    // 20 minutes is written with the Arabic unit, not "20m".
    expect(find.text('20 د'), findsOneWidget);
    expect(find.textContaining(RegExp(r'\d+[hm]\b')), findsNothing);
    // The progress card shows the rate once, not the stat-card numbers again.
    expect(find.text('80%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
