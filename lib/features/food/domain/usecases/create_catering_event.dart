import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/catering_event.dart';
import '../repositories/catering_event_repository.dart';
import '../../data/models/create_catering_event_request.dart';

/// Use case for creating a catering event
class CreateCateringEvent {
  CreateCateringEvent(this._repository);

  final CateringEventRepository _repository;

  Future<Either<Failure, CateringEvent>> call(
    CreateCateringEventRequest request,
  ) async {
    return await _repository.createCateringEvent(request);
  }
}

