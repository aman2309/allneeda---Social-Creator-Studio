import '../models/business_tag_response_model.dart';

abstract class BusinessTagRemoteDataSource {
  Future<BusinessTagResponseModel> getAllBusinessTags({
    int page = 1,
    int limit = 20,
    bool status = true,
    String? search,
  });
}
