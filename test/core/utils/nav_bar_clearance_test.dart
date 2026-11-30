import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:found_it/core/utils/nav_bar_clearance.dart';

void main() {
  Future<(double, EdgeInsets)> measure(
    WidgetTester tester, {
    double bottomInset = 0,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late double space;
    late EdgeInsets padding;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          home: Builder(
            builder: (context) {
              final data = MediaQuery.of(context)
                  .copyWith(padding: EdgeInsets.only(bottom: bottomInset));
              return MediaQuery(
                data: data,
                child: Builder(
                  builder: (context) {
                    space = NavBarClearance.of(context);
                    padding = NavBarClearance.padding(context);
                    return const SizedBox.shrink();
                  },
                ),
              );
            },
          ),
        ),
      ),
    );

    return (space, padding);
  }

  testWidgets('reserves the dock, its margin, a gap and the safe area', (
    tester,
  ) async {
    final (space, padding) = await measure(tester, bottomInset: 24);

    expect(space, 68 + 14 + 12 + 24);
    expect(padding, const EdgeInsets.only(bottom: 118));
  });

  testWidgets('follows the device bottom inset', (tester) async {
    final (space, _) = await measure(tester, bottomInset: 34);

    expect(space, 68 + 14 + 12 + 34);
  });
}
