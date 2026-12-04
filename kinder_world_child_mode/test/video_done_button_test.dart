import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/features/child_mode/learn/data/lesson_catalog.dart';
import 'package:kinder_world/features/child_mode/learn/learn_screen.dart';

void main() {
  group('"I\'m done" waits for half the video', () {
    test('half the length, rounded up', () {
      expect(skillVideoUnlockSeconds(videoUrl: 'v.mp4', durationSeconds: 84),
          42);
      expect(skillVideoUnlockSeconds(videoUrl: 'v.mp4', durationSeconds: 61),
          31);
    });

    test('30 seconds when the length is unknown', () {
      expect(skillVideoUnlockSeconds(videoUrl: 'v.mp4'), 30);
      expect(skillVideoUnlockSeconds(videoUrl: 'v.mp4', durationSeconds: 0),
          30);
    });

    test('no wait without a video', () {
      expect(skillVideoUnlockSeconds(durationSeconds: 84), 0);
      expect(skillVideoUnlockSeconds(videoUrl: '  ', durationSeconds: 84), 0);
    });
  });

  testWidgets('with no video the button is open straight away',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [Locale('en'), Locale('ar')],
          home: SkillVideoScreen(videoTitle: 'رسم قطة'),
        ),
      ),
    );
    await tester.pump();

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'أنهيت!'),
    );
    expect(button.onPressed, isNotNull);
  });

  test('educational subject cards lead to their lesson path', () {
    expect(lessonPathForSubjectTitle('Math'), 'math');
    expect(lessonPathForSubjectTitle('English'), 'reading');
    expect(lessonPathForSubjectTitle('Arabic'), isNull);
    expect(lessonsForSubject('science'), hasLength(3));
    expect(lessonsForSubject('arabic'), isEmpty);
  });
}
