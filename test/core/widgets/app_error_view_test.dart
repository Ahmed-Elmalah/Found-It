import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:found_it/core/widgets/app_error_view.dart';

import '../../helpers/test_app.dart';

void main() {
  group('AppErrorView', () {
    testWidgets('shows the default title, the message and Retry', (tester) async {
      var retries = 0;
      await pumpTestApp(
        tester,
        AppErrorView(message: 'Check your connection.', onRetry: () => retries++),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Check your connection.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('app_error_retry')));
      expect(retries, 1);
    });

    testWidgets('hides Retry when there is no onRetry', (tester) async {
      await pumpTestApp(tester, const AppErrorView(message: 'Not allowed.'));

      expect(find.byKey(const ValueKey('app_error_retry')), findsNothing);
    });

    testWidgets('uses a custom title and is translated in Arabic', (tester) async {
      await pumpTestApp(
        tester,
        AppErrorView(message: 'x', title: 'Custom', onRetry: () {}),
      );
      expect(find.text('Custom'), findsOneWidget);

      await pumpTestApp(tester, AppErrorView(message: 'x', onRetry: () {}), rtl: true);
      expect(find.text('حدث خطأ ما'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsWidgets);
    });

    testWidgets('compact version renders in dark mode', (tester) async {
      await pumpTestApp(
        tester,
        AppErrorView(message: 'x', compact: true, onRetry: () {}),
        dark: true,
      );
      expect(find.byType(AppErrorView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
