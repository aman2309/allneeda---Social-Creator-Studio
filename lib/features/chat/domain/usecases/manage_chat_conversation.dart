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

  Future<Either<Failure, void>> leaveGroup(int conversationId) =>
      repository.leaveGroup(conversationId);

  Future<Either<Failure, void>> markRead(int conversationId) =>
      repository.markRead(conversationId);

  Future<Either<Failure, void>> markAllRead({List<int>? conversationIds}) =>
      repository.markAllRead(conversationIds: conversationIds);

  Future<Either<Failure, void>> deleteMessage(
    int messageId, {
    String scope = 'everyone',
  }) => repository.deleteMessage(messageId, scope: scope);

  Future<Either<Failure, void>> setReaction(int messageId, String emoji) =>
      repository.setReaction(messageId, emoji);

  Future<Either<Failure, void>> removeReaction(int messageId) =>
      repository.removeReaction(messageId);

  Future<Either<Failure, void>> setArchived(
    int conversationId,
    bool archived, {
    bool keepArchivedOnNewMessage = false,
  }) {
    return repository.setArchived(
      conversationId: conversationId,
      archived: archived,
      keepArchivedOnNewMessage: keepArchivedOnNewMessage,
    );
  }

  Future<Either<Failure, void>> setLocked(int conversationId, bool locked) {
    return repository.setLocked(conversationId: conversationId, locked: locked);
  }

  Future<Either<Failure, void>> deleteConversation(int conversationId) =>
      repository.deleteConversation(conversationId);

  Future<Either<Failure, void>> bulkDelete(List<int> conversationIds) =>
      repository.bulkDeleteConversations(conversationIds);

  Future<Either<Failure, void>> setMuted(int conversationId, bool muted) {
    return repository.setMuted(conversationId: conversationId, muted: muted);
  }

  Future<Either<Failure, void>> setPinned(int conversationId, bool pinned) {
    return repository.setPinned(conversationId: conversationId, pinned: pinned);
  }

  Future<Either<Failure, void>> transferOwnership({
    required int conversationId,
    required int newOwnerId,
  }) {
    return repository.transferOwnership(
      conversationId: conversationId,
      newOwnerId: newOwnerId,
    );
  }

  Future<Either<Failure, void>> updateGroupInfo({
    required int conversationId,
    String? name,
    String? description,
    String? avatarUrl,
  }) {
    return repository.updateGroupInfo(
      conversationId: conversationId,
      name: name,
      description: description,
      avatarUrl: avatarUrl,
    );
  }

  Future<Either<Failure, void>> updateGroupSettings({
    required int conversationId,
    bool? canEditInfo,
    bool? canSendMessages,
    bool? canAddMembers,
    bool? requireAdminApproval,
    bool? allowLinkInvites,
  }) {
    return repository.updateGroupSettings(
      conversationId: conversationId,
      canEditInfo: canEditInfo,
      canSendMessages: canSendMessages,
      canAddMembers: canAddMembers,
      requireAdminApproval: requireAdminApproval,
      allowLinkInvites: allowLinkInvites,
    );
  }

  Future<Either<Failure, void>> updateMemberRole({
    required int conversationId,
    required int userId,
    required String role,
  }) {
    return repository.updateMemberRole(
      conversationId: conversationId,
      userId: userId,
      role: role,
    );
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
