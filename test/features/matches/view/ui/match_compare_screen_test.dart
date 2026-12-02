import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/core/router/safe_navigation.dart';
import 'package:found_it/core/widgets/app_error_view.dart';
import 'package:found_it/core/widgets/app_shimmer.dart';
import 'package:found_it/features/matches/domain/entities/match_entity.dart';
import 'package:found_it/features/matches/domain/entities/match_report_summary.dart';
import 'package:found_it/features/matches/domain/entities/matches_failure.dart';
import 'package:found_it/features/matches/domain/repositories/matches_repository.dart';
import 'package:found_it/features/matches/domain/use_cases/get_match_details_use_case.dart';
import 'package:found_it/features/matches/domain/use_cases/get_my_matches_count_use_case.dart';
import 'package:found_it/features/matches/domain/use_cases/get_my_matches_use_case.dart';
import 'package:found_it/features/matches/domain/use_cases/reject_match_use_case.dart';
import 'package:found_it/features/matches/view/cubit/matches_cubit.dart';
import 'package:found_it/features/matches/view/ui/match_compare_screen.dart';
import 'package:found_it/features/matches/view/widgets/comparison_field_row.dart';
import 'package:found_it/features/matches/view/widgets/private_details_banner.dart';

import '../../../../helpers/test_app.dart';

class _FakeMatchesRepo implements MatchesRepository {
  final MatchEntity match;
  bool shouldFail = false;
  int loadDetailsCalls = 0;

  _FakeMatchesRepo(this.match);

  @override
  Future<List<MatchEntity>> getMyMatches({String? reportId}) async => [match];

  @override
  Future<MatchEntity> getMatchDetails(String matchId) async {
    loadDetailsCalls++;
    if (shouldFail) throw const MatchesFailure(MatchesFailureType.network);
    return match;
  }

  @override
  Future<void> rejectMatch(String matchId) async {}

  @override
  Future<int> getMyMatchesCount() async => 1;
}

void main() {
  group('MatchCompareScreen Widget Tests', () {
    late _FakeMatchesRepo fakeRepo;
    late MatchesCubit cubit;

    final mockMatch = MatchEntity(
      matchId: 'match_123',
      status: 'potential',
      similarity: 88,
      source: 'auto',
      ownershipVerified: false,
      iAmFinder: false,
      createdAt: DateTime.now(),
      otherUserName: 'Omar S.',
      myReport: MatchReportSummary(
        id: 'rep_1',
        refCode: 'RPT-1001',
        type: 'lost',
        title: 'MacBook Pro 14"',
        description: 'Silver M2 Pro, small scratch on top',
        categoryNameEn: 'Electronics',
        categoryNameAr: 'إلكترونيات',
        cityNameEn: 'Cairo',
        cityNameAr: 'القاهرة',
        areaNameEn: 'Nasr City',
        areaNameAr: 'مدينة نصر',
        itemDate: DateTime(2026, 11, 10),
        status: 'matching',
      ),
      otherReport: MatchReportSummary(
        id: 'rep_2',
        refCode: 'RPT-1002',
        type: 'found',
        title: 'Found Apple Laptop in Cafe',
        description: 'Found on table 4, locked with password',
        categoryNameEn: 'Electronics',
        categoryNameAr: 'إلكترونيات',
        cityNameEn: 'Cairo',
        cityNameAr: 'القاهرة',
        areaNameEn: 'Nasr City',
        areaNameAr: 'مدينة نصر',
        itemDate: DateTime(2026, 11, 11),
        status: 'matching',
      ),
    );

    setUp(() {
      SafeNavigation.resetForTest();
      fakeRepo = _FakeMatchesRepo(mockMatch);
      cubit = MatchesCubit(
        getMyMatches: GetMyMatchesUseCase(fakeRepo),
        getMatchDetails: GetMatchDetailsUseCase(fakeRepo),
        rejectMatchUseCase: RejectMatchUseCase(fakeRepo),
        getMyMatchesCount: GetMyMatchesCountUseCase(fakeRepo),
      )..setMatchDetails(mockMatch);
    });

    tearDown(() async {
      await cubit.close();
    });

    Widget wrapWithCubit(Widget child) {
      return BlocProvider<MatchesCubit>.value(
        value: cubit,
        child: child,
      );
    }

    testWidgets('renders comparison header, private details banner and rows',
        (tester) async {
      await pumpTestApp(
        tester,
        wrapWithCubit(MatchCompareScreen(match: mockMatch)),
        padded: false,
      );

      expect(find.text('Match comparison'), findsOneWidget);
      expect(find.text('88% Match'), findsOneWidget);
      expect(find.byType(PrivateDetailsBanner), findsOneWidget);
      expect(find.byType(ComparisonFieldRow), findsWidgets);
      expect(find.text('Your report'), findsOneWidget);
      expect(find.text('Matched report'), findsOneWidget);
      expect(find.text('Start chat'), findsOneWidget);
      expect(find.text('Not my item'), findsOneWidget);
    });

    testWidgets('triggers onStartChat and onNotMyItem callbacks',
        (tester) async {
      var chatStarted = false;
      var notMyItemTapped = false;

      await pumpTestApp(
        tester,
        wrapWithCubit(
          MatchCompareScreen(
            match: mockMatch,
            onStartChat: () => chatStarted = true,
            onNotMyItem: () => notMyItemTapped = true,
          ),
        ),
        padded: false,
      );

      await tester.tap(find.text('Start chat'));
      await tester.pump();
      expect(chatStarted, isTrue);

      await tester.tap(find.text('Not my item'));
      await tester.pump();
      expect(notMyItemTapped, isTrue);
    });

    testWidgets('loads and renders comparison when only matchId is provided',
        (tester) async {
      await pumpTestApp(
        tester,
        wrapWithCubit(const MatchCompareScreen(matchId: 'match_123')),
        padded: false,
      );

      expect(find.text('Match comparison'), findsOneWidget);
      expect(find.text('88% Match'), findsOneWidget);
      expect(find.text('MacBook Pro 14"'), findsOneWidget);
    });

    testWidgets(
        'when iMustAnswer is true, shows "Answer verification questions" instead of "Start chat" and opens /matches/:id/verify',
        (tester) async {
      final matchRequiringAnswers = MatchEntity(
        matchId: 'match_789',
        status: 'potential',
        similarity: 88,
        source: 'auto',
        ownershipVerified: false,
        iAmFinder: false,
        createdAt: DateTime(2026, 11, 20),
        otherUserName: 'Omar S.',
        myReport: mockMatch.myReport,
        otherReport: mockMatch.otherReport,
        claimStatus: 'pending',
        iMustAnswer: true,
        questionsCount: 2,
      );
      cubit.setMatchDetails(matchRequiringAnswers);

      final router = GoRouter(
        initialLocation: AppRoutes.matchComparePath('match_789'),
        routes: [
          GoRoute(
            path: AppRoutes.matchCompare,
            builder: (_, _) => wrapWithCubit(
              MatchCompareScreen(
                matchId: 'match_789',
                match: matchRequiringAnswers,
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.claimVerify,
            builder: (_, state) => Scaffold(
              body: Text('VERIFY:${state.pathParameters['id']}'),
            ),
          ),
        ],
      );

      await pumpTestRouterApp(tester, router);

      expect(find.text('Answer verification questions'), findsOneWidget);
      expect(find.text('Start chat'), findsNothing);
      expect(find.text('Not my item'), findsOneWidget);

      await tester.tap(find.text('Answer verification questions'));
      await tester.pumpAndSettle();

      expect(find.text('VERIFY:match_789'), findsOneWidget);
    });

    testWidgets('shows AppShimmerDetails while loading match details',
        (tester) async {
      final loadingCubit = MatchesCubit(
        getMyMatches: GetMyMatchesUseCase(fakeRepo),
        getMatchDetails: GetMatchDetailsUseCase(fakeRepo),
        rejectMatchUseCase: RejectMatchUseCase(fakeRepo),
        getMyMatchesCount: GetMyMatchesCountUseCase(fakeRepo),
      );
      addTearDown(loadingCubit.close);

      await pumpTestApp(
        tester,
        BlocProvider.value(
          value: loadingCubit,
          child: const MatchCompareScreen(matchId: 'match_123'),
        ),
        padded: false,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AppShimmerDetails), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows AppErrorView on error and retries loadDetails',
        (tester) async {
      fakeRepo.shouldFail = true;
      final errorCubit = MatchesCubit(
        getMyMatches: GetMyMatchesUseCase(fakeRepo),
        getMatchDetails: GetMatchDetailsUseCase(fakeRepo),
        rejectMatchUseCase: RejectMatchUseCase(fakeRepo),
        getMyMatchesCount: GetMyMatchesCountUseCase(fakeRepo),
      );
      addTearDown(errorCubit.close);

      await errorCubit.loadDetails('match_123');
      expect(fakeRepo.loadDetailsCalls, 1);

      await pumpTestApp(
        tester,
        BlocProvider.value(
          value: errorCubit,
          child: const MatchCompareScreen(matchId: 'match_123'),
        ),
        padded: false,
      );

      expect(find.byType(AppErrorView), findsOneWidget);

      fakeRepo.shouldFail = false;
      await tester.tap(find.byKey(const ValueKey('app_error_retry')));
      await tester.pumpAndSettle();

      expect(fakeRepo.loadDetailsCalls, 2);
      expect(find.text('MacBook Pro 14"'), findsOneWidget);
    });

    testWidgets('fast double tap on Start chat pushes only one route',
        (tester) async {
      var chatBuildCount = 0;
      final router = GoRouter(
        initialLocation: AppRoutes.matchComparePath('match_123'),
        routes: [
          GoRoute(
            path: AppRoutes.matchCompare,
            builder: (_, _) => wrapWithCubit(
              MatchCompareScreen(matchId: 'match_123', match: mockMatch),
            ),
          ),
          GoRoute(
            path: AppRoutes.chat,
            builder: (_, _) {
              chatBuildCount++;
              return const Scaffold(body: Text('CHAT SCREEN'));
            },
          ),
        ],
      );

      await pumpTestRouterApp(tester, router);

      final startChatButton = find.text('Start chat');
      await tester.tap(startChatButton);
      await tester.tap(startChatButton);
      await tester.pumpAndSettle();

      expect(find.text('CHAT SCREEN'), findsOneWidget);
      expect(chatBuildCount, 1);
    });

    testWidgets(
        'hides empty "Your report" card and column when myReport is null (manual match)',
        (tester) async {
      final manualMatch = MatchEntity(
        matchId: 'match_manual',
        status: 'potential',
        similarity: 0,
        source: 'manual',
        ownershipVerified: false,
        iAmFinder: false,
        createdAt: DateTime(2026, 11, 20),
        otherUserName: 'Sara K.',
        myReport: null,
        otherReport: mockMatch.otherReport,
      );
      cubit.setMatchDetails(manualMatch);

      await pumpTestApp(
        tester,
        wrapWithCubit(MatchCompareScreen(match: manualMatch)),
        padded: false,
      );

      expect(find.text('Your report'), findsNothing);
      expect(find.text('Matched report'), findsOneWidget);
      expect(find.text('Found Apple Laptop in Cafe'), findsOneWidget);
      expect(find.text('—'), findsNothing);
    });
  });
}
