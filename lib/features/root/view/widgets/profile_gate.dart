import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:found_it/core/di/injection.dart';
import 'package:found_it/core/localization/app_localizations.dart';
import 'package:found_it/core/widgets/app_error_view.dart';
import 'package:found_it/features/auth/view/cubit/auth_cubit.dart';

/// Wraps the main tabs. When the user is logged in but the profile could not
/// be loaded (the app was opened offline), the tabs would run with no user
/// and no city, so this shows "You're offline" + Retry instead.
///
/// Retry (or coming back to the app) calls [AuthCubit.reloadUser]. Once the
/// profile loads, [child] is built normally with the right user and city.
class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key, required this.child, this.authCubit});

  final Widget child;

  /// For tests. Defaults to the app's [AuthCubit].
  final AuthCubit? authCubit;

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> with WidgetsBindingObserver {
  late final AuthCubit _auth = widget.authCubit ?? sl<AuthCubit>();
  bool _retrying = false;

  static bool _profileMissing(AuthState state) =>
      state.isLoggedIn == true && state.user == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _profileMissing(_auth.state)) {
      unawaited(_retry());
    }
  }

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    await _auth.reloadUser();
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      bloc: _auth,
      builder: (context, state) {
        if (!_profileMissing(state)) return widget.child;

        final l10n = AppLocalizations.of(context);
        return Scaffold(
          key: const ValueKey('profile_gate_offline'),
          body: SafeArea(
            child: _retrying
                ? const Center(child: CircularProgressIndicator())
                : AppErrorView(
                    icon: Icons.wifi_off_rounded,
                    title: l10n.profileGateTitle,
                    message: l10n.profileGateMessage,
                    onRetry: _retry,
                  ),
          ),
        );
      },
    );
  }
}
