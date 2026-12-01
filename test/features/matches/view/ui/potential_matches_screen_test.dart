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
import 'package:found_it/features/matches/view/ui/potential_matches_screen.dart';
import 'package:found_it/features/matches/view/widgets/match_card.dart';

import '../../../../helpers/test_app.dart';

class _FakeMatchesRepo implements MatchesRepository {
  bool shouldFail = false;
  int loadMatchesCalls = 0;
  List<MatchEntity> matchesToReturn = const [];

  @override
  Future<List<MatchEntity>> getMyMatches({String? reportId}) async {
    loadMatchesCalls++;
    if (shouldFail) throw const MatchesFailure(MatchesFailureType.network);
    return matchesToReturn;
  }

  @override
  Future<MatchEntity> getMatchDetails(String matchId) =>
      throw UnimplementedError();

  @override
  Future<void> rejectMatch(String matchId) async {}

  @override
  Future<int> getMyMatchesCount() async => 0;
}

void main() {
  setUp(() {
    SafeNavigation.resetForTest();
  });

  group('PotentialMatchesScreen Widget Tests', () {
    final mockMatch = MatchEntity(
      matchId: 'match_123',
      status: 'potential',
      similarity: 92,
      source: 'auto',
      ownershipVerified: false,
      iAmFinder: false,
      createdAt: DateTime.now(),
      otherUserName: 'Mona K.',
      myReport: MatchReportSummary(
        id: 'rep_1',
        refCode: 'RPT-1001',
        type: 'lost',
        title: 'Black Leather Wallet',
        categoryNameEn: 'Wallets',
        categoryNameAr: 'محافظ',
        cityNameEn: 'Cairo',
        cityNameAr: 'القاهرة',
        areaNameEn: 'Maadi',
        areaNameAr: 'المعادي',
        itemDate: DateTime(2026, 11, 1),
        status: 'matching',
      ),
      otherReport: MatchReportSummary(
        id: 'rep_2',
        refCode: 'RPT-1002',
        type: 'found',
        title: 'Brown Leather Wallet with IDs',
        categoryNameEn: 'Wallets',
        categoryNameAr: 'محافظ',
        cityNameEn: 'Cairo',
        cityNameAr: 'القاهرة',
        areaNameEn: 'Maadi',
        areaNameAr: 'المعادي',
        itemDate: DateTime(2026, 11, 2),
        status: 'matching',
      ),
    );

    testWidgets('shows empty state when no matches exist', (tester) async {
      await pumpTestApp(
        tester,
        const PotentialMatchesScreen(initialMatches: []),
        padded: false,
      );

      expect(find.text('No potential matches yet'), findsOneWidget);
      expect(
        find.textContaining('We\'ll notify you automatically'),
        findsOneWidget,
      );
    });

    testWidgets('renders match card with similarity % and action buttons',
        (tester) async {
      await pumpTestApp(
        tester,
        PotentialMatchesScreen(initialMatches: [mockMatch]),
        padded: false,
      );
      await tester.pumpAndSettle();

      expect(find.byType(MatchCard), findsOneWidget);
      expect(find.text('92% Match'), findsOneWidget);
      expect(find.text('Brown Leather Wallet with IDs'), findsOneWidget);
      expect(find.text('View match'), findsOneWidget);
      expect(find.text('Dismiss'), findsOneWidget);
    });

    testWidgets('dismissing a match removes it from the list', (tester) async {
      await pumpTestApp(
        tester,
        PotentialMatchesScreen(initialMatches: [mockMatch]),
        padded: false,
      );
      await tester.pumpAndSettle();

      expect(find.byType(MatchCard), findsOneWidget);

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      expect(find.byType(MatchCard), findsNothing);
      expect(find.text('Match dismissed'), findsOneWidget);
    });

    testWidgets('tapping "View match" navigates to matchCompare route',
        (tester) async {
      final router = GoRouter(
        initialLocation: AppRoutes.matches,
        routes: [
          GoRoute(
            path: AppRoutes.matches,
            builder: (_, _) => PotentialMatchesScreen(
              initialMatches: [mockMatch],
            ),
          ),
          GoRoute(
            path: AppRoutes.matchCompare,
            builder: (_, state) => const Scaffold(
              body: Text('COMPARE SCREEN'),
            ),
          ),
        ],
      );

      await pumpTestRouterApp(tester, router);

      await tester.tap(find.text('View match'));
      await tester.pumpAndSettle();

      expect(find.text('COMPARE SCREEN'), findsOneWidget);
    });

    testWidgets(
        'when iMustAnswer is true, MatchCard shows "Answer verification questions" and navigates to /matches/:id/verify',
        (tester) async {
      final matchRequiringAnswers = MatchEntity(
        matchId: 'match_456',
        status: 'potential',
        similarity: 90,
        source: 'auto',
        ownershipVerified: false,
        iAmFinder: false,
        createdAt: DateTime(2026, 11, 20),
        otherUserName: 'Mona K.',
        myReport: mockMatch.myReport,
        otherReport: mockMatch.otherReport,
        claimStatus: 'pending',
        iMustAnswer: true,
        questionsCount: 2,
      );

      final router = GoRouter(
        initialLocation: AppRoutes.matches,
        routes: [
          GoRoute(
            path: AppRoutes.matches,
            builder: (_, _) => PotentialMatchesScreen(
              initialMatches: [matchRequiringAnswers],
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
      expect(find.text('View match'), findsOneWidget);
      expect(find.text('Dismiss'), findsOneWidget);

      await tester.tap(find.text('Answer verification questions'));
      await tester.pumpAndSettle();

      expect(find.text('VERIFY:match_456'), findsOneWidget);
    });

    testWidgets('shows AppShimmerList while loading', (tester) async {
      final repo = _FakeMatchesRepo();
      final cubit = MatchesCubit(
        getMyMatches: GetMyMatchesUseCase(repo),
        getMatchDetails: GetMatchDetailsUseCase(repo),
        rejectMatchUseCase: RejectMatchUseCase(repo),
        getMyMatchesCount: GetMyMatchesCountUseCase(repo),
      );
      addTearDown(cubit.close);

      await pumpTestApp(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const PotentialMatchesScreen(),
        ),
        padded: false,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AppShimmerList), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows AppErrorView on error and retries via cubit',
        (tester) async {
      final repo = _FakeMatchesRepo()..shouldFail = true;
      final cubit = MatchesCubit(
        getMyMatches: GetMyMatchesUseCase(repo),
        getMatchDetails: GetMatchDetailsUseCase(repo),
        rejectMatchUseCase: RejectMatchUseCase(repo),
        getMyMatchesCount: GetMyMatchesCountUseCase(repo),
      );
      addTearDown(cubit.close);

      await cubit.loadMatches();
      expect(repo.loadMatchesCalls, 1);

      await pumpTestApp(
        tester,
        BlocProvider.value(
          value: cubit,
          child: const PotentialMatchesScreen(),
        ),
        padded: false,
      );

      expect(find.byType(AppErrorView), findsOneWidget);

      repo.shouldFail = false;
      repo.matchesToReturn = [mockMatch];

      await tester.tap(find.byKey(const ValueKey('app_error_retry')));
      await tester.pumpAndSettle();

      expect(repo.loadMatchesCalls, 2);
      expect(find.byType(MatchCard), findsOneWidget);
    });

    testWidgets('fast double tap on View match pushes only one route',
        (tester) async {
      var compareBuildCount = 0;
      final router = GoRouter(
        initialLocation: AppRoutes.matches,
        routes: [
          GoRoute(
            path: AppRoutes.matches,
            builder: (_, _) => PotentialMatchesScreen(
              initialMatches: [mockMatch],
            ),
          ),
          GoRoute(
            path: AppRoutes.matchCompare,
            builder: (_, _) {
              compareBuildCount++;
              return const Scaffold(body: Text('COMPARE SCREEN'));
            },
          ),
        ],
      );

      await pumpTestRouterApp(tester, router);

      final viewButton = find.text('View match');
      await tester.tap(viewButton);
      await tester.tap(viewButton);
      await tester.pumpAndSettle();

      expect(find.text('COMPARE SCREEN'), findsOneWidget);
      expect(compareBuildCount, 1);
    });
  });
}
