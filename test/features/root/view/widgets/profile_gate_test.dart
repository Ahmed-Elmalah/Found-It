import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/features/auth/domain/auth_failure.dart';
import 'package:found_it/features/auth/domain/auth_repository.dart';
import 'package:found_it/features/auth/domain/get_current_user_use_case.dart';
import 'package:found_it/features/auth/domain/has_active_session_use_case.dart';
import 'package:found_it/features/auth/domain/logout_use_case.dart';
import 'package:found_it/features/auth/domain/sign_up_params.dart';
import 'package:found_it/features/auth/domain/user_entity.dart';
import 'package:found_it/features/auth/domain/watch_auth_state_use_case.dart';
import 'package:found_it/features/auth/view/cubit/auth_cubit.dart';
import 'package:found_it/features/root/view/widgets/profile_gate.dart';

import '../../../../helpers/test_app.dart';

const _user = UserEntity(
  id: 'u1',
  email: 'a@b.com',
  fullName: 'Ahmed',
  cityId: 'city-cairo',
);

class _FakeAuthRepository implements AuthRepository {
  bool offline = true;
  final _changes = StreamController<bool>.broadcast();

  @override
  bool hasActiveSession() => true;

  @override
  Stream<bool> authStateChanges() => _changes.stream;

  @override
  Future<UserEntity?> getCurrentUser() async {
    if (offline) throw const AuthFailure(AuthFailureType.network);
    return _user;
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> signUp(SignUpParams params) => throw UnimplementedError();
}

Future<AuthCubit> _startedCubit(_FakeAuthRepository repo) async {
  final cubit = AuthCubit(
    watchAuthState: WatchAuthStateUseCase(repo),
    getCurrentUser: GetCurrentUserUseCase(repo),
    logout: LogoutUseCase(repo),
    hasActiveSession: HasActiveSessionUseCase(repo),
  );
  await cubit.start();
  return cubit;
}

void main() {
  testWidgets('opened offline: shows "You\'re offline", Retry opens the app', (
    tester,
  ) async {
    final repo = _FakeAuthRepository();
    final auth = await _startedCubit(repo);
    addTearDown(auth.close);

    await pumpTestApp(
      tester,
      ProfileGate(authCubit: auth, child: const Text('TABS')),
    );
    await tester.pumpAndSettle();

    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('TABS'), findsNothing);

    // Still offline: Retry keeps the offline screen.
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text("You're offline"), findsOneWidget);

    // Connection back: Retry loads the profile and shows the tabs.
    repo.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('TABS'), findsOneWidget);
    expect(find.text("You're offline"), findsNothing);
    expect(auth.state.user, _user);
  });

  testWidgets('profile loaded: shows the tabs directly', (tester) async {
    final repo = _FakeAuthRepository()..offline = false;
    final auth = await _startedCubit(repo);
    addTearDown(auth.close);

    await pumpTestApp(
      tester,
      ProfileGate(authCubit: auth, child: const Text('TABS')),
    );
    await tester.pumpAndSettle();

    expect(find.text('TABS'), findsOneWidget);
    expect(find.text("You're offline"), findsNothing);
  });

  testWidgets('the tab pages are not built until the profile loads', (
    tester,
  ) async {
    final repo = _FakeAuthRepository();
    final auth = await _startedCubit(repo);
    addTearDown(auth.close);
    final builtWithCity = <String?>[];

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              ProfileGate(authCubit: auth, child: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (_, _) {
                    builtWithCity.add(auth.state.user?.cityId);
                    return const Text('HOME TAB');
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
    await pumpTestRouterApp(tester, router);
    await tester.pumpAndSettle();

    expect(find.text("You're offline"), findsOneWidget);
    expect(builtWithCity, isEmpty);

    repo.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('HOME TAB'), findsOneWidget);
    expect(builtWithCity, everyElement('city-cairo'));
    expect(builtWithCity, isNotEmpty);
  });

  testWidgets('Arabic offline screen', (tester) async {
    final auth = await _startedCubit(_FakeAuthRepository());
    addTearDown(auth.close);

    await pumpTestApp(
      tester,
      ProfileGate(authCubit: auth, child: const Text('TABS')),
      rtl: true,
      dark: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('أنت غير متصل بالإنترنت'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
