import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

class ConnectChat {
  const ConnectChat(this.repository);

  final ChatRepository repository;

  bool get isConnected => repository.isSocketConnected;

  Future<Either<Failure, void>> call() => repository.connect();

  Future<Either<Failure, void>> disconnect() => repository.disconnect();
}
