import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/localization/l10n/app_localizations_ar.dart';
import 'package:kinder_world/core/models/admin_cms_models.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/core/network/network_service.dart';
import 'package:kinder_world/core/storage/secure_storage.dart';
import 'package:kinder_world/core/theme/app_theme.dart';
import 'package:kinder_world/core/theme/theme_palette.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/content/admin_content_management_screen.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:logger/logger.dart';

class _Storage extends SecureStorage {
  @override
  Future<String?> getAuthToken() async => null;

  @override
  Future<String?> getUserRole() async => null;

  @override
  Future<String?> getChildSession() async => null;
}

final _math = {
  'id': 1,
  'axis_key': 'educational',
  'slug': 'math',
  'title_en': 'Math',
  'title_ar': 'الرياضيات',
  'content_count': 24,
  'quiz_count': 6,
};

final _crafts = {
  'id': 3,
  'axis_key': 'educational',
  'slug': 'crafts-and-handmade-projects',
  'title_en': 'Crafts and handmade projects for curious hands',
  'title_ar': 'الأشغال اليدوية والمشاريع الصغيرة للأيدي الفضولية',
  'content_count': 1,
  'quiz_count': 0,
};

/// Answers in the shape the API really sends.
class _Repo extends AdminManagementRepository {
  _Repo({this.empty = false})
      : super(
          network: NetworkService(secureStorage: _Storage(), logger: Logger()),
          storage: _Storage(),
        );

  final bool empty;

  @override
  Future<AdminCmsCatalogResponse> fetchCmsCatalog({String axisKey = ''}) async =>
      AdminCmsCatalogResponse(
        axes: [
          for (final axis in [
            ('educational', 'Educational', 'تعليمي', 6, 84, 12),
            ('behavioral', 'Behavioral', 'سلوكي', 4, 31, 5),
            ('skillful', 'Skillful', 'مهاري', 3, 22, 0),
          ])
            AdminCmsAxisSummary.fromJson({
              'key': axis.$1,
              'title_en': axis.$2,
              'title_ar': axis.$3,
              'category_count': axis.$4,
              'content_count': axis.$5,
              'quiz_count': axis.$6,
            }),
        ],
        categories: empty
            ? const []
            : [
                AdminCmsCategory.fromJson(_math),
                AdminCmsCategory.fromJson(_crafts),
              ],
      );

  @override
  Future<AdminPagedResponse<AdminCmsContent>> fetchContents({
    String search = '',
    String status = '',
    int? categoryId,
    String axisKey = '',
    String contentType = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    final items = empty
        ? <AdminCmsContent>[]
        : [
            AdminCmsContent.fromJson({
              'id': 7,
              'axis_key': 'educational',
              'content_type': 'video',
              'status': 'published',
              'title_en': 'Counting with fruit',
              'title_ar': 'العدّ مع الفاكهة',
              'description_en': 'Count apples and bananas from one to ten.',
              'description_ar': 'نعدّ التفاح والموز من واحد إلى عشرة.',
              'category': _math,
              'quiz_count': 2,
            }),
            AdminCmsContent.fromJson({
              'id': 8,
              'axis_key': 'educational',
              'content_type': 'lesson',
              'status': 'draft',
              'title_en': 'A very long lesson title that keeps going and going',
              'title_ar': '',
              'category': _crafts,
            }),
          ];
    return AdminPagedResponse(
      items: items,
      pagination: {'page': 1, 'total_pages': 1, 'total': items.length},
    );
  }

  @override
  Future<AdminPagedResponse<AdminCmsQuiz>> fetchQuizzes({
    String status = '',
    int? categoryId,
    String axisKey = '',
    int? contentId,
    int page = 1,
  }) async {
    final items = empty
        ? <AdminCmsQuiz>[]
        : [
            AdminCmsQuiz.fromJson({
              'id': 4,
              'status': 'review',
              'title_en': 'Numbers quiz',
              'title_ar': 'اختبار الأرقام',
              'question_count': 5,
              'category': _math,
            }),
          ];
    return AdminPagedResponse(
      items: items,
      pagination: {'page': 1, 'total_pages': 1, 'total': items.length},
    );
  }
}

const _admin = AdminUser(
  id: 1,
  email: 'admin@kinderworld.app',
  name: 'Alaa',
  isActive: true,
  roles: ['super_admin'],
  permissions: [
    'admin.content.view',
    'admin.content.create',
    'admin.content.edit',
    'admin.content.publish',
    'admin.content.delete',
  ],
);

Widget _host({
  String language = 'en',
  bool dark = false,
  bool empty = false,
}) {
  return ProviderScope(
    overrides: [
      currentAdminProvider.overrideWithValue(_admin),
      adminManagementRepositoryProvider.overrideWithValue(_Repo(empty: empty)),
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
      home: const Scaffold(body: AdminContentManagementScreen()),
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

Future<void> _openTab(WidgetTester tester, String label) async {
  final tab = find.widgetWithText(Tab, label);
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

void main() {
  test('Arabic counts use the right noun form', () {
    final ar = AppLocalizationsAr();
    expect(ar.adminCmsQuizCount(1), 'اختبار واحد');
    expect(ar.adminCmsQuizCount(2), 'اختباران');
    expect(ar.adminCmsQuizCount(5), '5 اختبارات');
    expect(ar.adminCmsQuizCount(12), '12 اختبارًا');
    expect(ar.adminCmsCategoryCount(6), '6 فئات');
    expect(ar.adminCmsQuestionCount(11), '11 سؤالًا');
  });

  testWidgets('areas show labelled counts, titles in the page language',
      (tester) async {
    _size(tester, 1280, 1400);
    await tester.pumpWidget(_host(language: 'ar'));
    await _settle(tester);

    expect(find.text('6 فئات • 84 محتوى • 12 اختبارًا'), findsOneWidget);
    expect(find.textContaining('6 / 84 / 12'), findsNothing);
    expect(find.text('تعليمي'), findsOneWidget);
    expect(find.text('Educational'), findsNothing);
    expect(find.text('الرياضيات'), findsOneWidget);
    expect(find.text('Math'), findsNothing);
    expect(find.text('24 محتوى • 6 اختبارات'), findsOneWidget);
    // The page refreshes; it does not "retry".
    expect(find.text('تحديث'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsNothing);
  });

  testWidgets('row actions sit behind one menu', (tester) async {
    _size(tester, 1280, 1400);
    await tester.pumpWidget(_host());
    await _settle(tester);

    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byTooltip('More'), findsNWidgets(2)); // two categories

    await _openTab(tester, 'Contents');
    expect(find.text('Counting with fruit'), findsOneWidget);
    expect(find.byTooltip('More'), findsNWidgets(2));
    expect(find.widgetWithText(OutlinedButton, 'Delete'), findsNothing);

    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    expect(find.text('Unpublish'), findsOneWidget);
  });

  testWidgets('empty lists say so', (tester) async {
    _size(tester, 390, 1600);
    await tester.pumpWidget(_host(empty: true));
    await _settle(tester);
    expect(find.byIcon(Icons.folder_off_outlined), findsOneWidget);

    await _openTab(tester, 'Quizzes');
    expect(find.byIcon(Icons.quiz_outlined), findsWidgets);
  });

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1280.0]) {
        final tag = '$language, dark: $dark, ${width.toInt()} wide';
        testWidgets('content screen fits ($tag)', (tester) async {
          _size(tester, width, 2400);
          await tester.pumpWidget(_host(language: language, dark: dark));
          await _settle(tester);
          expect(tester.takeException(), isNull);

          final l10n = language == 'ar'
              ? ['المحتويات', 'الاختبارات']
              : ['Contents', 'Quizzes'];
          for (final tab in l10n) {
            await _openTab(tester, tab);
            expect(tester.takeException(), isNull, reason: tab);
          }
        });
      }
    }
  }
}
