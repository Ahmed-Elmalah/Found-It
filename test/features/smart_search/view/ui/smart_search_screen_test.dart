import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/core/router/safe_navigation.dart';
import 'package:found_it/core/widgets/app_error_view.dart';
import 'package:found_it/features/reports/domain/entities/create_report_prefill.dart';
import 'package:found_it/core/widgets/report_card.dart';
import 'package:found_it/features/explore/domain/get_categories_use_case.dart';
import 'package:found_it/features/explore/domain/get_city_areas_use_case.dart';
import 'package:found_it/features/smart_search/domain/entities/smart_search_failure.dart';
import 'package:found_it/features/smart_search/domain/use_cases/smart_search_use_cases.dart';
import 'package:found_it/features/smart_search/view/cubit/smart_search_cubit.dart';
import 'package:found_it/features/smart_search/view/ui/smart_search_screen.dart';

import '../../../../helpers/test_app.dart';
import '../../smart_search_fixtures.dart';

void main() {
  late FakeSmartSearchRepository repository;
  late SmartSearchCubit cubit;

  setUp(() async {
    repository = FakeSmartSearchRepository();
    final explore = FakeExploreRepository();
    cubit = SmartSearchCubit(
      analyzeDescription: AnalyzeDescriptionUseCase(repository),
      refineSearch: RefineSmartSearchUseCase(repository),
      getCategories: GetCategoriesUseCase(explore),
      getCityAreas: GetCityAreasUseCase(explore),
    );
    await cubit.init(cityId: cairoId);
  });

  tearDown(() => cubit.close());

  Future<void> pumpScreen(WidgetTester tester, {bool rtl = false, bool dark = false}) {
    return pumpTestApp(
      tester,
      BlocProvider.value(value: cubit, child: const SmartSearchScreen()),
      padded: false,
      rtl: rtl,
      dark: dark,
    );
  }

  Future<void> describe(WidgetTester tester, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('smart_search_description')),
        matching: find.byType(EditableText),
      ),
      text,
    );
    await tester.tap(find.byKey(const ValueKey('smart_search_submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
  }

  testWidgets('shows the description form', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Describe what you lost or found'), findsOneWidget);
    expect(find.text('Search with AI'), findsOneWidget);
    expect(find.textContaining('Google Gemini'), findsOneWidget);
  });

  testWidgets('a too short text shows a hint and calls nothing', (tester) async {
    await pumpScreen(tester);

    await describe(tester, 'abc');

    expect(find.text('Write a little more so we can understand.'), findsOneWidget);
    expect(repository.analyzeCalls, isEmpty);
  });

  testWidgets('results: chips, count, report card and "report it"', (tester) async {
    await pumpScreen(tester);

    await describe(tester, 'I lost a brown wallet in the metro');

    expect(find.byKey(const ValueKey('smart_search_results')), findsOneWidget);
    expect(find.text('Searching found reports'), findsOneWidget);
    expect(find.text('Wallets'), findsOneWidget);
    expect(find.text('Maadi'), findsOneWidget);
    expect(find.text('Downtown'), findsOneWidget);
    expect(find.byKey(const ValueKey('smart_chip_date')), findsOneWidget);
    expect(find.text('18 smart searches left today'), findsOneWidget);
    expect(find.text('1 matching report'), findsOneWidget);
    expect(find.byType(ReportCard), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('smart_search_report_it')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text("Can't find it? Report it as lost"), findsOneWidget);
  });

  testWidgets('removing an area chip searches again', (tester) async {
    await pumpScreen(tester);
    await describe(tester, 'I lost a brown wallet in the metro');

    await tester.tap(find.byKey(const ValueKey('smart_chip_area_$maadiId')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(repository.searchCalls.single.areaIds, [downtownId]);
    expect(find.text('Maadi'), findsNothing);
    expect(find.text('No matching reports'), findsOneWidget);
  });

  testWidgets('follow-up question: answer is sent', (tester) async {
    repository.onAnalyze =
        (answers) => analyzeResult(followUp: answers.isEmpty ? 'Leather or fabric?' : null);
    await pumpScreen(tester);
    await describe(tester, 'I lost my wallet');

    expect(find.byKey(const ValueKey('smart_search_follow_up')), findsOneWidget);
    expect(find.text('Leather or fabric?'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('smart_search_answer')),
        matching: find.byType(EditableText),
      ),
      'Leather',
    );
    await tester.tap(find.byKey(const ValueKey('smart_search_send_answer')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(repository.analyzeCalls.last.answers.single.answer, 'Leather');
    expect(find.byKey(const ValueKey('smart_search_follow_up')), findsNothing);
  });

  testWidgets('daily limit: no retry, offers the normal search', (tester) async {
    repository.analyzeError = const SmartSearchFailure(SmartSearchFailureType.dailyLimit);
    await pumpScreen(tester);
    await describe(tester, 'I lost a brown wallet');

    expect(find.byKey(const ValueKey('smart_search_daily_limit')), findsOneWidget);
    expect(find.text('Daily limit reached'), findsOneWidget);
    expect(find.text('Use normal search'), findsOneWidget);
    expect(find.byKey(const ValueKey('app_error_retry')), findsNothing);
  });

  testWidgets('AI busy: retry analyzes again', (tester) async {
    repository.analyzeError = const SmartSearchFailure(SmartSearchFailureType.aiUnavailable);
    await pumpScreen(tester);
    await describe(tester, 'I lost a brown wallet');

    expect(find.byType(AppErrorView), findsOneWidget);
    repository.analyzeError = null;
    await tester.ensureVisible(find.byKey(const ValueKey('app_error_retry')));
    await tester.tap(find.byKey(const ValueKey('app_error_retry')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(repository.analyzeCalls, hasLength(2));
    expect(find.byKey(const ValueKey('smart_search_results')), findsOneWidget);
  });

  testWidgets('Arabic + dark mode render the results', (tester) async {
    await pumpScreen(tester, rtl: true, dark: true);
    await describe(tester, 'ضاعت مني محفظة بني في المترو');

    expect(find.text('ما فهمناه'), findsOneWidget);
    expect(find.text('المعادي'), findsOneWidget);
    expect(find.text('بلاغ واحد مطابق'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Report it" opens Create Report filled in from the AI draft', (
    tester,
  ) async {
    SafeNavigation.resetForTest();
    Object? openedWith;
    final router = GoRouter(
      initialLocation: '/smart',
      routes: [
        GoRoute(
          path: '/smart',
          builder: (_, _) => BlocProvider.value(
            value: cubit,
            child: const SmartSearchScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.createReport,
          builder: (_, state) {
            openedWith = state.extra;
            return const Scaffold(body: Text('CREATE REPORT PAGE'));
          },
        ),
      ],
    );
    await pumpTestRouterApp(tester, router);
    await tester.pumpAndSettle();

    await describe(tester, 'I lost a brown wallet in the metro');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('smart_search_report_it')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('smart_search_report_it')));
    await tester.pumpAndSettle();

    expect(find.text('CREATE REPORT PAGE'), findsOneWidget);
    expect(
      openedWith,
      CreateReportPrefill(
        isLost: true,
        title: 'محفظة بني',
        description:
            'محفظة بني ضاعت يوم الأربعاء الماضي خلال جولة بين المعادي ووسط البلد ومترو الأنفاق.',
        privateDetails: 'مبلغ 200 جنيه وبطاقة شخصية باسم أحمد',
        categoryId: walletsId,
        areaId: maadiId,
        itemDate: DateTime(2026, 11, 25),
      ),
    );
  });
}
