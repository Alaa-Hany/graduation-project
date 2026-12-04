import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/widgets/child_design_system.dart';
import 'package:kinder_world/core/widgets/gamification_widgets.dart';

Widget _host(Widget child, {required bool reduce}) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

class _Loop extends StatefulWidget {
  const _Loop();

  @override
  State<_Loop> createState() => _LoopState();
}

class _LoopState extends State<_Loop> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.loopUnlessReduced(context, reverse: true, rest: 0.5);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  testWidgets('a loop parks at rest, then resumes when allowed',
      (tester) async {
    await tester.pumpWidget(_host(const _Loop(), reduce: true));
    await tester.pump(); // localizations load before the first real frame
    final state = tester.state<_LoopState>(find.byType(_Loop));
    expect(state.controller.isAnimating, isFalse);
    expect(state.controller.value, 0.5);

    await tester.pumpWidget(_host(const _Loop(), reduce: false));
    expect(state.controller.isAnimating, isTrue);

    await tester.pumpWidget(_host(const _Loop(), reduce: true));
    expect(state.controller.isAnimating, isFalse);
    expect(state.controller.value, 0.5);
  });

  for (final (name, widget) in [
    ('typing dots', const TypingDotsIndicator()),
    ('streak counter', const StreakCounter(streak: 4)),
  ]) {
    testWidgets('$name loops normally', (tester) async {
      await tester.pumpWidget(_host(widget, reduce: false));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('$name keeps still with reduce motion', (tester) async {
      await tester.pumpWidget(_host(widget, reduce: true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isFalse);
    });
  }
}
