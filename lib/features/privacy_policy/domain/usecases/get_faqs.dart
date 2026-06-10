import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/faq.dart';
import '../repositories/faq_repository.dart';

/// Use case for getting FAQs
class GetFaqs {
  const GetFaqs(this.repository);

  final FaqRepository repository;

  Future<Either<Failure, List<Faq>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getFaqs(page: page, limit: limit);
  }
}

