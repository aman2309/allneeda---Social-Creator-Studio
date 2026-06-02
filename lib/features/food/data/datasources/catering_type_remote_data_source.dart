import '../models/catering_type_model.dart';

/// Remote data source interface for catering types
abstract class CateringTypeRemoteDataSource {
  Future<List<CateringTypeModel>> getCateringTypes({
    int page = 1,
    int limit = 10,
  });
}

