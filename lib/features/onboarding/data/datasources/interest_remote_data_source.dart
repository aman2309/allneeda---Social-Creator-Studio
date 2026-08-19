import '../models/interest_model.dart';

/// Remote data source for the interest-selection step
abstract class InterestRemoteDataSource {
  /// Get all interests
  Future<List<InterestModel>> getAllInterests();
}
