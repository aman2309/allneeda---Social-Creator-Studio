import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

/// Use case for sending typing indicator
class SendTypingIndicator {
  const SendTypingIndicator(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, void>> call({
    required int conversationId,
    required bool isTyping,
  }) {
    return repository.sendTypingIndicator(
      conversationId: conversationId,
      isTyping: isTyping,
    );
  }
}
