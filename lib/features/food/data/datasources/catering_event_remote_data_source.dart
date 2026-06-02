import '../models/catering_event_model.dart';
import '../models/create_catering_event_request.dart';

/// Remote data source for catering event operations
abstract class CateringEventRemoteDataSource {
  /// Create a new catering event
  Future<CateringEventModel> createCateringEvent(
    CreateCateringEventRequest request,
  );
}

