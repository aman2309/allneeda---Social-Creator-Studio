import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

class ManageChatConversation {
  const ManageChatConversation(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, void>> join(int conversationId) =>
      repository.joinConversation(conversationId);

  void leave(int conversationId) =>
      repository.leaveConversation(conversationId);

  Future<Either<Failure, void>> markRead(int conversationId) =>
      repository.markRead(conversationId);

  Future<Either<Failure, void>> setMuted(int conversationId, bool muted) {
    return repository.setMuted(conversationId: conversationId, muted: muted);
  }

  Future<Either<Failure, void>> setPinned(int conversationId, bool pinned) {
    return repository.setPinned(conversationId: conversationId, pinned: pinned);
  }

  Future<Either<Failure, void>> report({
    required int conversationId,
    required String reason,
    String? description,
  }) {
    return repository.reportConversation(
      conversationId: conversationId,
      reason: reason,
      description: description,
    );
  }
}
