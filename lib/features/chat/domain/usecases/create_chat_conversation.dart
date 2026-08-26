import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_conversation.dart';
import '../repositories/chat_repository.dart';

class CreateChatConversation {
  const CreateChatConversation(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, ChatConversation>> oneToOne({
    required int participantId,
    required int currentUserId,
  }) {
    return repository.createOneToOne(
      participantId: participantId,
      currentUserId: currentUserId,
    );
  }

  Future<Either<Failure, ChatConversation>> group({
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  }) {
    return repository.createGroup(
      groupName: groupName,
      participantIds: participantIds,
      currentUserId: currentUserId,
    );
  }

  Future<Either<Failure, ChatConversation>> addGroupMembers({
    required int conversationId,
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  }) {
    return repository.addGroupMembers(
      conversationId: conversationId,
      groupName: groupName,
      participantIds: participantIds,
      currentUserId: currentUserId,
    );
  }
}
