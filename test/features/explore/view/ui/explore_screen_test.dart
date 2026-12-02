import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/core/constants/app_durations.dart';
import 'package:found_it/core/router/safe_navigation.dart';
import 'package:found_it/core/utils/nav_bar_clearance.dart';
import 'package:found_it/features/explore/domain/get_categories_use_case.dart';
import 'package:found_it/features/explore/domain/get_city_areas_use_case.dart';
import 'package:found_it/features/explore/domain/get_city_by_id_use_case.dart';
import 'package:found_it/features/explore/domain/search_reports_use_case.dart';
import 'package:found_it/features/explore/view/cubit/search_cubit.dart';
import 'package:found_it/features/explore/view/cubit/search_state.dart';
import 'package:found_it/features/explore/view/ui/explore_screen.dart';

import '../../../../helpers/test_app.dart';
import '../../helpers/fake_explore_repository.dart';

/// Report ids whose details page was built, in order.
final openedReports = <String>[];

Future<SearchCubit> _pump(
  WidgetTester tester, {
  FakeExploreRepository? repository,
  bool dark = false,
  bool rtl = false,
}) async {
  final repo = repository ?? FakeExploreRepository();
  final cubit = SearchCubit(
    getCityById: GetCityByIdUseCase(repo),
    searchReports: SearchReportsUseCase(repo),
    getCategories: GetCategoriesUseCase(repo),
    getCityAreas: GetCityAreasUseCase(repo),
  );

  final router = GoRouter(
    initialLocation: '/explore',
    routes: [
      GoRoute(
        path: '/explore',
        builder: (_, _) => BlocProvider(
          create: (_) => cubit..init(cityId: 'city-cairo'),
          child: const ExploreScreen(),
        ),
      ),
      GoRoute(
        path: '/smart-search',
        builder: (_, _) => const Scaffold(body: Text('SMART SEARCH PAGE')),
      ),
      GoRoute(
        path: '/reports/:id',
        builder: (_, state) {
          openedReports.add(state.pathParameters['id']!);
          return const Scaffold(body: Text('REPORT DETAILS PAGE'));
        },
      ),
    ],
  );
  await pumpTestRouterApp(tester, router, dark: dark, rtl: rtl);
  await tester.pumpAndSettle();

  return cubit;
}

Future<void> _waitForDebounce(WidgetTester tester) async {
  await tester.pump(
    AppDurations.searchDebounce + const Duration(milliseconds: 20),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'shows AI Smart Search, category/area/date filters and hides Lost/Found quick pills and cards until search',
    (tester) async {
      final cubit = await _pump(tester);

      expect(cubit.state.status, SearchStatus.success);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Cairo'), findsOneWidget); // city chip
      expect(find.text('Describe what you lost'), findsOneWidget);
      expect(find.text('Search with AI'), findsOneWidget);

      // Category, Area and Date filters are showcased in discovery view.
      expect(find.text('Category'), findsOneWidget);
      expect(find.text('Area / District'), findsOneWidget);
      expect(find.text('Date range'), findsOneWidget);
      expect(find.text('Start date'), findsOneWidget);
      expect(find.text('End date'), findsOneWidget);

      // No filter icon inside search bar, no Lost/Found quick pills, and no feed cards until search.
      expect(find.byIcon(Icons.tune_rounded), findsNothing);
      expect(find.byKey(const ValueKey('explore_quick_lost')), findsNothing);
      expect(find.byKey(const ValueKey('explore_quick_found')), findsNothing);
      expect(find.textContaining('active reports'), findsNothing);
      expect(find.text('AirPods Pro, white case'), findsNothing);
      expect(find.text('Black leather wallet'), findsNothing);
    },
  );

  testWidgets('tapping a category pill filters and reveals matching cards', (
    tester,
  ) async {
    await _pump(tester);

    await tester.ensureVisible(find.text('Bags'));
    await tester.tap(find.text('Bags'));
    await tester.pumpAndSettle();

    expect(find.textContaining('active reports'), findsOneWidget);
    expect(find.text('Brown leather handbag'), findsOneWidget);
    expect(find.text('AirPods Pro, white case'), findsNothing);
  });

  testWidgets('has no back button (Explore is a tab)', (tester) async {
    await _pump(tester);

    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('the smart search card opens AI Smart Search', (tester) async {
    SafeNavigation.resetForTest();
    await _pump(tester);

    expect(find.text('Describe what you lost'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('smart_search_entry')));
    await tester.pumpAndSettle();

    expect(find.text('SMART SEARCH PAGE'), findsOneWidget);
  });

  testWidgets('a fast double tap on a report opens its details only once', (
    tester,
  ) async {
    SafeNavigation.resetForTest();
    openedReports.clear();
    await _pump(tester);

    await tester.enterText(find.byType(TextField).first, 'wallet');
    await _waitForDebounce(tester);

    final card = find.text('Black leather wallet');
    await tester.tap(card);
    await tester.tap(card, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('REPORT DETAILS PAGE'), findsOneWidget);
    expect(openedReports, hasLength(1));

    // One back press returns to Explore (no second copy underneath).
    final router = GoRouter.of(tester.element(find.text('REPORT DETAILS PAGE')));
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);
  });

  testWidgets('reserves clearance for the floating nav bar below results', (
    tester,
  ) async {
    await _pump(tester);

    await tester.enterText(find.byType(TextField).first, 'a');
    await _waitForDebounce(tester);

    final list = tester.widget<ListView>(find.byType(ListView));
    final context = tester.element(find.byType(ExploreScreen));

    expect(list.padding, NavBarClearance.padding(context));
    expect(
      (list.padding! as EdgeInsets).bottom,
      greaterThanOrEqualTo(68 + 14),
    );
  });

  testWidgets('typing searches after the debounce', (tester) async {
    await _pump(tester);

    await tester.enterText(find.byType(TextField).first, 'wallet');
    await _waitForDebounce(tester);

    expect(find.textContaining('1 active reports'), findsOneWidget);
    expect(find.text('Black leather wallet'), findsOneWidget);
    expect(find.text('AirPods Pro, white case'), findsNothing);
  });

  testWidgets('tapping an area pill filters and reveals matching cards', (
    tester,
  ) async {
    final cubit = await _pump(tester);

    await tester.ensureVisible(find.text('Zamalek'));
    await tester.tap(find.text('Zamalek'));
    await tester.pumpAndSettle();

    expect(cubit.state.areaIds, ['area-zamalek']);
    expect(find.textContaining('3 active reports'), findsOneWidget);
    expect(find.text('AirPods Pro, white case'), findsOneWidget);
  });

  testWidgets('no matches shows the empty state and Clear filters resets to discovery view', (
    tester,
  ) async {
    await _pump(tester);

    await tester.enterText(find.byType(TextField).first, 'zzzzz');
    await _waitForDebounce(tester);

    expect(find.text('No matching reports found.'), findsOneWidget);
    expect(find.text('Try adjusting your search filters.'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(find.text('Search with AI'), findsOneWidget);
    expect(find.text('AirPods Pro, white case'), findsNothing);
  });

  testWidgets('a failure shows Retry and retrying loads the discovery view', (
    tester,
  ) async {
    final repository = FakeExploreRepository()..shouldFail = true;
    await _pump(tester, repository: repository);

    expect(find.text("Couldn't load reports"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repository.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Describe what you lost'), findsOneWidget);
    expect(find.text('Search with AI'), findsOneWidget);
  });

  testWidgets('renders in dark mode and RTL without overflowing', (
    tester,
  ) async {
    final repository = FakeExploreRepository();
    await _pump(tester, repository: repository, dark: true, rtl: true);

    expect(find.text('استكشاف'), findsOneWidget);
    expect(find.text('صف ما فقدته'), findsOneWidget);
    expect(repository.lastAreaLang, 'ar');
    expect(tester.takeException(), isNull);
  });

  testWidgets('first load failed: Retry loads the city chip and filters too', (
    tester,
  ) async {
    final repository = FakeExploreRepository()..failInitialData = true;
    await _pump(tester, repository: repository);

    expect(find.text("Couldn't load reports"), findsOneWidget);
    expect(find.text('Cairo'), findsNothing); // no city chip yet

    repository.failInitialData = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Cairo'), findsOneWidget); // city chip back
    expect(find.text('Search with AI'), findsOneWidget);

    // Filters on screen have their data again
    expect(find.text('Bags'), findsOneWidget);
  });
}
