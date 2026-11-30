import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:found_it/core/widgets/app_shimmer.dart';
import 'package:found_it/core/widgets/app_staggered.dart';

import '../../helpers/test_app.dart';

void main() {
  group('AppShimmer', () {
    testWidgets('card list renders without overflow (light + dark)', (tester) async {
      for (final dark in [false, true]) {
        await pumpTestApp(tester, const AppShimmerList(itemCount: 3), dark: dark);
        await tester.pump(const Duration(milliseconds: 700));

        expect(find.byType(AppShimmerBox), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('tile list and details skeleton render', (tester) async {
      await pumpTestApp(tester, const AppShimmerList.tiles(itemCount: 4));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      await pumpTestApp(tester, const AppShimmerDetails(), padded: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AppShimmerBox), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('skeletons are hidden from screen readers', (tester) async {
      await pumpTestApp(tester, const AppShimmerList(itemCount: 1));
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.ancestor(
          of: find.byType(AppShimmerBox).first,
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
    });
  });

  group('staggered', () {
    testWidgets('item ends fully visible after the animation', (tester) async {
      await pumpTestApp(tester, const Text('item').staggered(3));
      // 150 ms delay (3 x 50) + 320 ms animation
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text('item'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
