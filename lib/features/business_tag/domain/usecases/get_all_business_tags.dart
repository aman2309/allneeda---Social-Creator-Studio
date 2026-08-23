import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/business_tag_response_model.dart';
import '../repositories/business_tag_repository.dart';

class GetAllBusinessTags {
  const GetAllBusinessTags(this._repository);

  final BusinessTagRepository _repository;

  Future<Either<Failure, BusinessTagResponseModel>> call(
    GetAllBusinessTagsParams params,
  ) {
    return _repository.getAllBusinessTags(params);
  }
}
