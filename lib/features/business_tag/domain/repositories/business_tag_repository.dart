import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/business_tag_response_model.dart';

class GetAllBusinessTagsParams {
  const GetAllBusinessTagsParams({
    this.page = 1,
    this.limit = 20,
    this.status = true,
    this.search,
  });

  final int page;
  final int limit;
  final bool status;
  final String? search;
}

abstract class BusinessTagRepository {
  Future<Either<Failure, BusinessTagResponseModel>> getAllBusinessTags(
    GetAllBusinessTagsParams params,
  );
}
