import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';

Widget _host(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('KwPressable opens with Tab + ${key.keyLabel}',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(
        KwPressable(
          onTap: () => taps++,
          child: const SizedBox(width: 100, height: 100),
        ),
      ));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('StickerCard opens with Tab + ${key.keyLabel}',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(
        StickerCard(
          onTap: () => taps++,
          child: const SizedBox(width: 100, height: 100),
        ),
      ));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(taps, 1);
    });
  }

  testWidgets('Enter works with the web shortcuts (ButtonActivateIntent)',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      // What WidgetsApp uses on the web: Enter is ButtonActivateIntent.
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ButtonActivateIntent(),
        SingleActivator(LogicalKeyboardKey.tab): NextFocusIntent(),
      },
      home: Scaffold(
        body: Center(
          child: KwPressable(
            onTap: () => taps++,
            child: const SizedBox(width: 100, height: 100),
          ),
        ),
      ),
    ));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('a card without onTap takes no focus', (tester) async {
    await tester.pumpWidget(_host(
      const StickerCard(child: SizedBox(width: 100, height: 100)),
    ));
    expect(find.byType(FocusableActionDetector), findsNothing);
  });
}
