import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:found_it/features/root/view/widgets/liquid_glass_bottom_nav_bar.dart';
import '../../../../helpers/test_app.dart';

void main() {
  testWidgets('renders all 4 tabs and center report Plus button in English', (tester) async {
    int selectedIndex = 0;
    bool reportTapped = false;

    await pumpTestApp(
      tester,
      LiquidGlassBottomNavBar(
        currentIndex: selectedIndex,
        onTap: (index) => selectedIndex = index,
        onReportTap: () => reportTapped = true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);

    // Tap Explore (index 1)
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(selectedIndex, 1);

    // Tap Report
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(reportTapped, isTrue);

    // Tap Messages (index 2)
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    expect(selectedIndex, 2);

    // Tap Profile (index 3)
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(selectedIndex, 3);
  });

  testWidgets('renders Arabic texts and RTL layout', (tester) async {
    await pumpTestApp(
      tester,
      LiquidGlassBottomNavBar(
        currentIndex: 0,
        onTap: (_) {},
        onReportTap: () {},
      ),
      rtl: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('استكشاف'), findsOneWidget);
    expect(find.text('إبلاغ'), findsOneWidget);
    expect(find.text('الرسائل'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);
  });

  testWidgets('renders in Dark mode without errors', (tester) async {
    await pumpTestApp(
      tester,
      LiquidGlassBottomNavBar(
        currentIndex: 2,
        onTap: (_) {},
        onReportTap: () {},
      ),
      dark: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiquidGlassBottomNavBar), findsOneWidget);
  });

  testWidgets('hides unread messages badge when unreadMessagesCount is 0', (tester) async {
    await pumpTestApp(
      tester,
      LiquidGlassBottomNavBar(
        currentIndex: 0,
        unreadMessagesCount: 0,
        onTap: (_) {},
        onReportTap: () {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0'), findsNothing);
    expect(find.text('2'), findsNothing);
  });

  testWidgets('displays dynamic unread messages count and clamps > 99 to 99+', (tester) async {
    await pumpTestApp(
      tester,
      LiquidGlassBottomNavBar(
        currentIndex: 0,
        unreadMessagesCount: 5,
        onTap: (_) {},
        onReportTap: () {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('5'), findsOneWidget);

    // Over 99
    await pumpTestApp(
      tester,
      LiquidGlassBottomNavBar(
        currentIndex: 0,
        unreadMessagesCount: 125,
        onTap: (_) {},
        onReportTap: () {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('99+'), findsOneWidget);
  });

  testWidgets('does not overflow with large system text scale in EN and AR', (tester) async {
    for (final rtl in [false, true]) {
      await pumpTestApp(
        tester,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: Scaffold(
            bottomNavigationBar: LiquidGlassBottomNavBar(
              currentIndex: 0,
              unreadMessagesCount: 12,
              onTap: (_) {},
              onReportTap: () {},
            ),
          ),
        ),
        rtl: rtl,
        padded: false,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
