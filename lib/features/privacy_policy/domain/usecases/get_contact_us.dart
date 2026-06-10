import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/contact_us.dart';
import '../repositories/contact_us_repository.dart';

/// Use case for getting Contact Us information
class GetContactUs {
  const GetContactUs(this.repository);

  final ContactUsRepository repository;

  Future<Either<Failure, List<ContactUs>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getContactUs(page: page, limit: limit);
  }
}

