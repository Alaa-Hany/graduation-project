import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/routing/route_paths.dart';

GoRouter _router(String initial) => GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: Routes.childProfile,
          builder: (_, __) => const Scaffold(body: Text('profile page')),
        ),
        GoRoute(
          path: Routes.childAchievements,
          builder: (_, __) => const Scaffold(
            body: ChildPageHeader(title: 'Achievements'),
          ),
        ),
      ],
    );

void main() {
  testWidgets(
      'opened by URL with nothing under it, back goes to the parent route',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp.router(routerConfig: _router(Routes.childAchievements)),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.text('profile page'), findsOneWidget);
    expect(find.text('Achievements'), findsNothing);
  });

  testWidgets('pushed on top of another page, back just closes it',
      (tester) async {
    final router = _router(Routes.childProfile);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    // The push future completes only when the page closes, so don't wait.
    unawaited(router.push(Routes.childAchievements));
    await tester.pumpAndSettle();
    expect(find.text('Achievements'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.text('profile page'), findsOneWidget);
    expect(find.text('Achievements'), findsNothing);
  });

  testWidgets('a Navigator.push page without a router still pops',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const Scaffold(body: ChildPageHeader(title: 'Inner')),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Inner'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
