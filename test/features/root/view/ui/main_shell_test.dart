import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:found_it/features/chat/domain/entities/chat_item_entity.dart';
import 'package:found_it/features/chat/domain/entities/chat_message_entity.dart';
import 'package:found_it/features/chat/domain/repositories/chat_repository.dart';
import 'package:found_it/features/chat/domain/use_cases/get_unread_messages_count_use_case.dart';
import 'package:found_it/features/chat/domain/use_cases/watch_incoming_messages_use_case.dart';
import 'package:found_it/features/chat/view/cubit/chat_badge_cubit.dart';
import 'package:found_it/features/root/view/ui/main_shell.dart';

import '../../../../helpers/test_app.dart';

class _FakeChatRepository implements ChatRepository {
  int unreadCount = 2;
  int getUnreadCalls = 0;
  final StreamController<void> incomingController =
      StreamController<void>.broadcast();

  @override
  Future<int> getUnreadMessagesCount() async {
    getUnreadCalls++;
    return unreadCount;
  }

  @override
  Stream<void> watchIncomingMessages() => incomingController.stream;

  @override
  Future<void> confirmOwnership(String matchId) async {}

  @override
  Future<ChatItemEntity> getMatchDetails(String matchId) async =>
      const ChatItemEntity(matchId: '1', status: 'chatting', otherUserName: 'A');

  @override
  Stream<List<ChatMessageEntity>> getMessages(String matchId) =>
      const Stream.empty();

  @override
  Future<List<ChatItemEntity>> getMyChats() async => [];

  @override
  Future<String> getSignedImageUrl(String path) async => '';

  @override
  Future<void> markMessagesRead(String matchId) async {}

  @override
  Future<void> rejectMatch(String matchId) async {}

  @override
  Future<void> sendMessage(
    String matchId, {
    String? body,
    String? imagePath,
  }) async {}

  @override
  Future<String> uploadChatImage(
    String matchId,
    List<int> bytes,
    String extension,
  ) async =>
      '';
}

void main() {
  testWidgets('MainShell starts ChatBadgeCubit, updates on realtime event, and reloads on resume', (
    tester,
  ) async {
    final repo = _FakeChatRepository();
    final cubit = ChatBadgeCubit(
      GetUnreadMessagesCountUseCase(repo),
      WatchIncomingMessagesUseCase(repo),
    );
    addTearDown(() async {
      await cubit.close();
      await repo.incomingController.close();
    });

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, navigationShell) => MainShell(
            navigationShell: navigationShell,
            chatBadgeCubit: cubit,
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (_, _) => const Scaffold(body: Text('HOME TAB')),
                ),
              ],
            ),
          ],
        ),
      ],
    );

    await pumpTestRouterApp(tester, router);
    await tester.pumpAndSettle();

    expect(find.text('HOME TAB'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(repo.getUnreadCalls, 1);

    // Realtime incoming message updates badge count after debounce.
    repo.unreadCount = 4;
    repo.incomingController.add(null);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('4'), findsOneWidget);
    expect(repo.getUnreadCalls, 2);

    // App returning to foreground triggers reload.
    repo.unreadCount = 7;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('7'), findsOneWidget);
    expect(repo.getUnreadCalls, 3);
  });
}
