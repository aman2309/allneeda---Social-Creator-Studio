import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/faq.dart';

/// Repository interface for FAQ
abstract class FaqRepository {
  Future<Either<Failure, List<Faq>>> getFaqs({
    int page = 1,
    int limit = 10,
  });
}

