import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';

Future<String> _label(
  WidgetTester tester,
  String locale,
  String raw, {
  bool withTime = true,
}) async {
  late String result;
  await tester.pumpWidget(
    Localizations(
      locale: Locale(locale),
      delegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Builder(builder: (context) {
        result = adminDateLabel(context, raw, withTime: withTime);
        return const SizedBox();
      }),
    ),
  );
  await tester.pump();
  return result;
}

final _easternDigits = RegExp('[٠-٩]');

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  testWidgets('Arabic dates use Western digits', (tester) async {
    final label = await _label(tester, 'ar', '2026-11-17T09:30:00');
    expect(label, isNot(contains(_easternDigits)));
    expect(label, contains('17'));
    expect(label, contains('نوفمبر'));
  });

  testWidgets('Arabic date without time keeps the year in Western digits',
      (tester) async {
    final label =
        await _label(tester, 'ar', '2026-11-17T09:30:00', withTime: false);
    expect(label, isNot(contains(_easternDigits)));
    expect(label, contains('2026'));
  });

  testWidgets('English is unchanged', (tester) async {
    final label =
        await _label(tester, 'en', '2026-11-17T09:30:00', withTime: false);
    expect(label, 'Nov 17, 2026');
  });

  testWidgets('text that is not a date comes back as it was', (tester) async {
    expect(await _label(tester, 'ar', 'soon'), 'soon');
  });
}
