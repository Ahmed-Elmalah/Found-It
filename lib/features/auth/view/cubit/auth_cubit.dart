import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:found_it/features/auth/domain/auth_failure.dart';
import 'package:found_it/features/auth/domain/get_current_user_use_case.dart';
import 'package:found_it/features/auth/domain/has_active_session_use_case.dart';
import 'package:found_it/features/auth/domain/logout_use_case.dart';
import 'package:found_it/features/auth/domain/user_entity.dart';
import 'package:found_it/features/auth/domain/watch_auth_state_use_case.dart';

part 'auth_state.dart';

/// App-wide auth session: one instance (lazy singleton) provided at the app
/// root. Screens read it with `context.read<AuthCubit>()`.
///
/// Call [start] once at app start. The city screen calls [cityChanged] after
/// the user picks a city; Profile calls [logout].
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required WatchAuthStateUseCase watchAuthState,
    required GetCurrentUserUseCase getCurrentUser,
    required LogoutUseCase logout,
    required HasActiveSessionUseCase hasActiveSession,
    Future<void> Function()? onSignedIn,
    Future<void> Function()? beforeLogout,
  }) : this._(
         watchAuthState,
         getCurrentUser,
         logout,
         hasActiveSession,
         onSignedIn,
         beforeLogout,
       );

  AuthCubit._(
    this._watchAuthState,
    this._getCurrentUser,
    this._logout,
    this._hasActiveSession,
    this._onSignedIn,
    this._beforeLogout,
  ) : super(const AuthState());

  final WatchAuthStateUseCase _watchAuthState;
  final GetCurrentUserUseCase _getCurrentUser;
  final LogoutUseCase _logout;
  final HasActiveSessionUseCase _hasActiveSession;

  /// Best-effort push registration (device token), wired in DI.
  final Future<void> Function()? _onSignedIn;

  /// Best-effort push cleanup, must run BEFORE `signOut()`.
  final Future<void> Function()? _beforeLogout;

  StreamSubscription<bool>? _subscription;
  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _subscription = _watchAuthState().listen((signedIn) {
      if (signedIn) {
        _loadUser();
      } else {
        _emitSignedOut();
      }
    });
    if (_hasActiveSession()) {
      await _loadUser();
    } else {
      _emitSignedOut();
    }
  }

  Future<void> _loadUser() async {
    AuthState next;
    try {
      final user = await _getCurrentUser();
      next = user == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, user: user);
      if (user != null) _notifySignedIn();
    } on AuthFailure {
      // Logged in but the profile is unknown (e.g. offline).
      next = const AuthState(status: AuthStatus.authenticated);
    }
    if (!isClosed) emit(next);
  }

  bool _reloadingUser = false;

  /// Tries again to load the profile when the user is logged in but it is
  /// unknown (the app started offline). Does nothing in any other state.
  /// Never throws: on failure the state stays "logged in, no profile".
  Future<void> reloadUser() async {
    if (_reloadingUser || state.isLoggedIn != true || state.user != null) {
      return;
    }
    _reloadingUser = true;
    try {
      await _loadUser();
    } finally {
      _reloadingUser = false;
    }
  }

  void _emitSignedOut() {
    if (!isClosed) emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Push registration / deep-link cleanup must never block the auth flow.
  void _notifySignedIn() {
    final onSignedIn = _onSignedIn;
    if (onSignedIn == null) return;
    unawaited(
      onSignedIn().catchError((Object error) {
        debugPrint('[AuthCubit] device token sync failed: $error');
      }),
    );
  }

  /// Throws [AuthFailure] and keeps the current state when sign out fails.
  Future<void> logout() async {
    // delete_device_token needs the session, so it runs before signOut().
    // A failure here is logged and ignored: it must not block logout.
    final beforeLogout = _beforeLogout;
    if (beforeLogout != null) {
      try {
        await beforeLogout();
      } catch (error) {
        debugPrint('[AuthCubit] device token cleanup failed: $error');
      }
    }
    await _logout();
    _emitSignedOut();
  }

  void cityChanged(String cityId) {
    final user = state.user;
    if (user == null || isClosed) return;
    emit(
      AuthState(
        status: AuthStatus.authenticated,
        user: user.copyWith(cityId: cityId),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
