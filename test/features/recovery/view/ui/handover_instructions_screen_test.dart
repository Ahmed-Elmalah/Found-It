import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:found_it/core/widgets/app_shimmer.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/features/recovery/domain/entities/handover_contact_entity.dart';
import 'package:found_it/features/recovery/domain/entities/recovery_failure.dart';
import 'package:found_it/features/recovery/domain/repositories/recovery_repository.dart';
import 'package:found_it/features/recovery/domain/use_cases/get_match_contact_use_case.dart';
import 'package:found_it/features/recovery/domain/use_cases/mark_item_recovered_use_case.dart';
import 'package:found_it/features/recovery/view/cubit/recovery_cubit.dart';
import 'package:found_it/features/recovery/view/cubit/recovery_state.dart';
import 'package:found_it/features/recovery/view/ui/handover_instructions_screen.dart';
import 'package:found_it/features/recovery/view/widgets/mark_recovered_button.dart';
import 'package:found_it/features/recovery/view/widgets/recovery_confirmation_dialog.dart';
import 'package:found_it/features/recovery/view/widgets/safety_guideline_tile.dart';
import 'package:found_it/features/recovery/view/widgets/verified_contact_card.dart';

import '../../../../helpers/test_app.dart';

class _FakeRecoveryRepo implements RecoveryRepository {
  final HandoverContactEntity contact;
  Completer<void>? recoverCompleter;
  Object? recoverError;

  _FakeRecoveryRepo(this.contact);

  @override
  Future<HandoverContactEntity> getMatchContact(String matchId) async => contact;

  @override
  Future<void> markItemRecovered(String matchId) async {
    if (recoverCompleter != null) {
      await recoverCompleter!.future;
    }
    if (recoverError != null) {
      throw recoverError!;
    }
  }
}

void main() {
  group('HandoverInstructionsScreen Widget Tests', () {
    const mockContact = HandoverContactEntity(
      fullName: 'Ahmed Hassan',
      phone: '+20 12 3456 7890',
      email: 'ahmed@foundit.com',
    );

    testWidgets('renders safety guidelines, contact card and recover button',
        (tester) async {
      await pumpTestApp(
        tester,
        const HandoverInstructionsScreen(contact: mockContact),
        padded: false,
      );

      expect(find.text('Handover instructions'), findsWidgets);
      expect(find.text('Safety guidelines'), findsOneWidget);
      expect(find.byType(SafetyGuidelineTile), findsWidgets);
      expect(find.byType(VerifiedContactCard), findsOneWidget);
      expect(find.text('Ahmed Hassan'), findsOneWidget);
      expect(find.text('+20 12 3456 7890'), findsOneWidget);
      expect(find.byType(MarkRecoveredButton), findsOneWidget);
    });

    testWidgets('tapping Mark as Item Recovered opens confirmation dialog',
        (tester) async {
      var recoveredCalled = false;

      await pumpTestApp(
        tester,
        HandoverInstructionsScreen(
          contact: mockContact,
          onRecovered: () => recoveredCalled = true,
        ),
        padded: false,
      );

      // Tap Mark as Item Recovered
      await tester.tap(find.text('Mark as Item Recovered'));
      await tester.pumpAndSettle();

      // Dialog is shown
      expect(find.byType(RecoveryConfirmationDialog), findsOneWidget);
      expect(find.text('Confirm Item Recovered'), findsOneWidget);

      // Confirm in dialog
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(recoveredCalled, isTrue);
    });

    testWidgets('renders loaded state via RecoveryCubit', (tester) async {
      final fakeRepo = _FakeRecoveryRepo(mockContact);
      final cubit = RecoveryCubit(
        getMatchContact: GetMatchContactUseCase(fakeRepo),
        markItemRecovered: MarkItemRecoveredUseCase(fakeRepo),
      );
      addTearDown(cubit.close);

      await pumpTestApp(
        tester,
        BlocProvider<RecoveryCubit>.value(
          value: cubit,
          child: const HandoverInstructionsScreen(matchId: 'match_123'),
        ),
        padded: false,
      );
      // the loading shimmer starts its animation on the next tick
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byType(AppShimmerList), findsOneWidget);

      cubit.emit(const HandoverContactLoaded(mockContact));
      await tester.pump();

      expect(find.text('Handover instructions'), findsWidgets);
      expect(find.text('Ahmed Hassan'), findsOneWidget);
    });

    testWidgets(
        'keeps handover content visible with loading while submitting and shows SnackBar on error',
        (tester) async {
      final fakeRepo = _FakeRecoveryRepo(mockContact)
        ..recoverCompleter = Completer<void>();
      final cubit = RecoveryCubit(
        getMatchContact: GetMatchContactUseCase(fakeRepo),
        markItemRecovered: MarkItemRecoveredUseCase(fakeRepo),
      );
      addTearDown(cubit.close);
      await cubit.loadContact('match_123');

      final router = GoRouter(
        initialLocation: AppRoutes.handoverPath('match_123'),
        routes: [
          GoRoute(
            path: AppRoutes.handover,
            builder: (_, state) => BlocProvider<RecoveryCubit>.value(
              value: cubit,
              child: HandoverInstructionsScreen(
                matchId: state.pathParameters['matchId'],
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.myReports,
            builder: (_, _) => const Scaffold(body: Text('MY REPORTS')),
          ),
        ],
      );

      await pumpTestRouterApp(tester, router);
      await tester.pumpAndSettle();

      // Confirm recovery
      await tester.tap(find.text('Mark as Item Recovered'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pump();

      // Content stays visible while submitting & button shows loading
      expect(find.byType(VerifiedContactCard), findsOneWidget);
      expect(find.text('Ahmed Hassan'), findsOneWidget);
      expect(find.byType(SafetyGuidelineTile), findsWidgets);
      final loadingBtn = tester.widget<MarkRecoveredButton>(
        find.byType(MarkRecoveredButton),
      );
      expect(loadingBtn.isLoading, isTrue);

      // Fail the RPC -> SnackBar appears & content remains visible with button re-enabled
      fakeRepo.recoverError =
          const RecoveryFailure(RecoveryFailureType.invalidState);
      fakeRepo.recoverCompleter!.complete();
      await tester.pumpAndSettle();

      expect(find.text('This item or match is already closed.'), findsOneWidget);
      expect(find.byType(VerifiedContactCard), findsOneWidget);
      expect(find.text('Ahmed Hassan'), findsOneWidget);
      final readyBtn = tester.widget<MarkRecoveredButton>(
        find.byType(MarkRecoveredButton),
      );
      expect(readyBtn.isLoading, isFalse);
    });
  });
}
