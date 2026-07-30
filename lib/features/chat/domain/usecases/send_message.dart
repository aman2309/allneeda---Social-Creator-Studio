import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Use case for sending a message
class SendMessage {
  const SendMessage(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, ChatMessage?>> call({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
    String? clientRequestId,
  }) {
    return repository.sendMessage(
      conversationId: conversationId,
      type: type,
      text: text,
      mediaUrl: mediaUrl,
      replyTo: replyTo,
      clientRequestId: clientRequestId,
    );
  }
}
