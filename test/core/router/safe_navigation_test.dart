import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/core/router/safe_navigation.dart';

import '../../helpers/test_app.dart';

void main() {
  setUp(SafeNavigation.resetForTest);

  GoRouter buildRouter() => GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => context.pushOnce('/details'),
                  child: const Text('OPEN'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/details',
            builder: (_, _) => const Scaffold(body: Text('DETAILS')),
          ),
        ],
      );

  int stackSize(GoRouter router) =>
      router.routerDelegate.currentConfiguration.matches.length;

  testWidgets('a fast double tap opens the screen only once', (tester) async {
    final router = buildRouter();
    await pumpTestRouterApp(tester, router);

    await tester.tap(find.text('OPEN'));
    await tester.tap(find.text('OPEN'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('DETAILS'), findsOneWidget);
    expect(stackSize(router), 2);
  });

  testWidgets('a later tap (after the cooldown) opens it again', (tester) async {
    final router = buildRouter();
    await pumpTestRouterApp(tester, router);

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    SafeNavigation.resetForTest(); // same as waiting for the cooldown
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(find.text('DETAILS'), findsOneWidget);
    expect(stackSize(router), 2);
  });
}
