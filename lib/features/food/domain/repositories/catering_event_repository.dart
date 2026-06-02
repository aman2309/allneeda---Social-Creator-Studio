import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/catering_event.dart';
import '../../data/models/create_catering_event_request.dart';

/// Repository interface for catering event operations
abstract class CateringEventRepository {
  /// Create a new catering event
  Future<Either<Failure, CateringEvent>> createCateringEvent(
    CreateCateringEventRequest request,
  );
}

