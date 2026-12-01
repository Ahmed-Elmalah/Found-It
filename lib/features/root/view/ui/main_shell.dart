import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/core/di/injection.dart';
import 'package:found_it/core/router/app_routes.dart';
import 'package:found_it/core/router/safe_navigation.dart';
import 'package:found_it/features/chat/view/cubit/chat_badge_cubit.dart';
import 'package:found_it/features/root/view/widgets/liquid_glass_bottom_nav_bar.dart';

/// The persistent application shell containing the [LiquidGlassBottomNavBar]
/// and hosting the root branches (Home, Explore, Messages, Profile).
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
    this.chatBadgeCubit,
  });

  final StatefulNavigationShell navigationShell;
  final ChatBadgeCubit? chatBadgeCubit;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  late ChatBadgeCubit _cubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = widget.chatBadgeCubit ?? sl<ChatBadgeCubit>();
    unawaited(_cubit.start());
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextCubit = widget.chatBadgeCubit ?? sl<ChatBadgeCubit>();
    if (!identical(nextCubit, _cubit)) {
      _cubit = nextCubit;
      unawaited(_cubit.start());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_cubit.loadUnreadCount());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        extendBody: true,
        body: widget.navigationShell,
        bottomNavigationBar: BlocBuilder<ChatBadgeCubit, int>(
          builder: (context, unreadCount) {
            return LiquidGlassBottomNavBar(
              currentIndex: widget.navigationShell.currentIndex,
              unreadMessagesCount: unreadCount,
              onTap: (index) {
                widget.navigationShell.goBranch(
                  index,
                  initialLocation: index == widget.navigationShell.currentIndex,
                );
              },
              onReportTap: () {
                context.pushOnce(AppRoutes.createReport);
              },
            );
          },
        ),
      ),
    );
  }
}
