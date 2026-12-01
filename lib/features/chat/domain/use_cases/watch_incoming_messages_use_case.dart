import 'package:found_it/features/chat/domain/repositories/chat_repository.dart';

class WatchIncomingMessagesUseCase {
  const WatchIncomingMessagesUseCase(this._repository);

  final ChatRepository _repository;

  Stream<void> call() => _repository.watchIncomingMessages();
}
