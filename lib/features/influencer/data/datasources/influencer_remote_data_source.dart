import '../models/influencer_application_model.dart';

/// Remote data source interface for influencer operations
abstract class InfluencerRemoteDataSource {
  /// Create influencer application
  Future<InfluencerApplicationResponseModel> createInfluencer(
    InfluencerApplicationModel application,
  );
}
