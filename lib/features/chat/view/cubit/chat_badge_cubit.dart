import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:found_it/features/chat/domain/use_cases/get_unread_messages_count_use_case.dart';
import 'package:found_it/features/chat/domain/use_cases/watch_incoming_messages_use_case.dart';

class ChatBadgeCubit extends Cubit<int> {
  ChatBadgeCubit(
    this._getUnreadMessagesCountUseCase,
    this._watchIncomingMessagesUseCase, {
    this.debounceDuration = const Duration(milliseconds: 300),
  }) : super(0);

  final GetUnreadMessagesCountUseCase _getUnreadMessagesCountUseCase;
  final WatchIncomingMessagesUseCase _watchIncomingMessagesUseCase;
  final Duration debounceDuration;

  StreamSubscription<void>? _incomingSubscription;
  Timer? _debounceTimer;

  /// Subscribes to incoming message events and loads the current unread count.
  /// Idempotent when a subscription is already active.
  Future<void> start() async {
    _subscribeToIncomingMessages();
    await loadUnreadCount();
  }

  void _subscribeToIncomingMessages() {
    if (_incomingSubscription != null || isClosed) return;

    _incomingSubscription = _watchIncomingMessagesUseCase().listen(
      (_) => _scheduleUnreadReload(),
      onError: (_) {
        // Keep existing badge state resilient on transient realtime errors.
      },
    );
  }

  void _scheduleUnreadReload() {
    if (isClosed) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      if (!isClosed) {
        unawaited(loadUnreadCount());
      }
    });
  }

  /// Unsubscribes from realtime updates and resets the count (e.g. on logout).
  Future<void> clear() async {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    await _incomingSubscription?.cancel();
    _incomingSubscription = null;
    if (!isClosed) {
      emit(0);
    }
  }

  Future<void> loadUnreadCount() async {
    try {
      final count = await _getUnreadMessagesCountUseCase();
      if (!isClosed) {
        emit(count < 0 ? 0 : count);
      }
    } catch (_) {
      // Keep existing count on error
    }
  }

  void updateCount(int count) {
    if (!isClosed) {
      emit(count < 0 ? 0 : count);
    }
  }

  void decrement([int amount = 1]) {
    if (!isClosed) {
      final newCount = (state - amount).clamp(0, 9999);
      emit(newCount);
    }
  }

  @override
  Future<void> close() async {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    await _incomingSubscription?.cancel();
    _incomingSubscription = null;
    return super.close();
  }
}
