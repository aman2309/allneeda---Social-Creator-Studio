import '../models/hobby_model.dart';

/// Remote data source for hobby operations
abstract class HobbyRemoteDataSource {
  /// Get all hobbies
  Future<List<HobbyModel>> getAllHobbies();
}
