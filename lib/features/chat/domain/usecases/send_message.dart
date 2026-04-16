import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

/// Use case for sending a message
class SendMessage {
  const SendMessage(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, void>> call({
    required int receiverId,
    String? message,
    String? fileImage,
    String? emozi,
  }) async {
    return await repository.sendMessage(
      receiverId: receiverId,
      message: message,
      fileImage: fileImage,
      emozi: emozi,
    );
  }
}

